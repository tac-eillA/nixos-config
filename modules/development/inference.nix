{ config, lib, pkgs, ... }:

let
  loom = pkgs.callPackage ../packages/loom.nix { };
  llama = pkgs.callPackage ../packages/llama-nano.nix { };
  user = config.local.user;
  modelRoot = "${config.users.users.${user.name}.home}/.local/share/pythia/models";
  inherit (import ./local-models.nix) models imageModels tailnetUrl;
  sd = pkgs.stable-diffusion-cpp.override { vulkanSupport = true; };
  image = imageModels.qwen-image;
  imageDir = "${modelRoot}/${baseNameOf image.id}";
  imageFiles = with image; [ diffusion encoder vision vae ];
  imagePath = component: "${imageDir}/${baseNameOf component.file}";
  nano = models.llama-nano;
  loomNano = models.loom-nano;
  loomNanoDir = "${modelRoot}/${baseNameOf loomNano.repo}";
  qwen = models.loom-qwen;
  loomUnbound = models.loom-unbound;
  loomUnboundSourceDir = "${modelRoot}/${baseNameOf loomUnbound.repo}";
  loomUnboundDir = "${modelRoot}/${baseNameOf loomUnbound.repo}-loom";
  nanoDir = "${modelRoot}/${baseNameOf nano.repo}";
  qwenDir = "${modelRoot}/${baseNameOf qwen.repo}";
  shards = map (file: "${nanoDir}/${file}") (builtins.attrNames nano.shards);
  loomUnboundLock = {
    schema_version = 2;
    scope = "assets";
    origins.checkpoint = {
      requested = {
        kind = "hf";
        repository = loomUnbound.repo;
        revision = loomUnbound.revision;
      };
      resolved.revision = loomUnbound.revision;
    };
    files = lib.mapAttrsToList (file: sha256: {
      origin = "@checkpoint/${file}";
      size = loomUnbound.shardSizes.${file};
      inherit sha256;
    }) loomUnbound.shards;
  };

  fetchWeights = name: dir: files: pkgs.writeShellApplication {
    inherit name;
    runtimeInputs = [ pkgs.curl pkgs.coreutils ];
    text = ''
      umask 077
      mkdir -p "${dir}"
      cd "${dir}"
      ${lib.concatMapStringsSep "\n" ({ repo, revision, file, hash }:
        let localFile = baseNameOf file;
        in ''
          if [[ -f "${localFile}" ]]; then
            echo "${hash}  ${localFile}" | sha256sum -c -
          else
            curl -fL --retry 5 -C - -o "${localFile}.part" \
              "https://huggingface.co/${repo}/resolve/${revision}/${file}"
            echo "${hash}  ${localFile}.part" | sha256sum -c -
            mv "${localFile}.part" "${localFile}"
          fi
        '') files}
    '';
  };
  fetchNano = fetchWeights "fetch-mistral-nano" nanoDir (lib.mapAttrsToList (file: hash: {
    inherit (nano) repo revision;
    inherit file hash;
  }) nano.shards);
  fetchUnboundSource = fetchWeights "fetch-mistral-unbound-source" loomUnboundSourceDir
    (lib.mapAttrsToList (file: hash: {
      inherit (loomUnbound) repo revision;
      inherit file hash;
    }) loomUnbound.shards);
  fetchLoomUnbound = pkgs.writeShellApplication {
    name = "fetch-loom-unbound";
    runtimeInputs = [
      pkgs.git
      pkgs.git-lfs
      pkgs.coreutils
      (pkgs.python3.withPackages (p: [ p.numpy ]))
    ];
    text = ''
      set -eu
      umask 077
      export HF_HUB_DISABLE_XET=1
      ${fetchUnboundSource}/bin/fetch-mistral-unbound-source

      pkg="${loomUnboundDir}"
      src="${loomUnboundSourceDir}"
      mkdir -p "$pkg"
      if [[ ! -f "$pkg/model.json" ]]; then
        tmp="$(mktemp -d)"
        trap 'rm -rf "$tmp"' EXIT
        git -C "$tmp" init -q
        git -C "$tmp" remote add origin https://huggingface.co/${loomUnbound.packageRepo}
        git -C "$tmp" lfs install --local >/dev/null
        git -C "$tmp" fetch -q --depth 1 origin ${loomUnbound.packageRevision}
        git -C "$tmp" checkout -q FETCH_HEAD
        cp -a "$tmp/." "$pkg/"
        rm -rf "$pkg/.git"
      fi

      python3 - <<'PY'
import json
from pathlib import Path
pkg = Path(r"${loomUnboundDir}")
lock = json.loads("""${builtins.toJSON loomUnboundLock}""")
(pkg / "source.lock.json").write_text(json.dumps(lock, indent=2) + "\n")
model_path = pkg / "model.json"
model = json.loads(model_path.read_text())
model["model"]["id"] = "${loomUnbound.id}"
model["model"]["name"] = "Mistral-5-Nano-95B-A7B-Unbound (native MXFP4/MXFP8 safetensors)"
model["model"]["description"] = "Mistral 5 Nano Unbound (${loomUnbound.repo}) converted from the native consolidated safetensors with MXFP4 routed experts, Q8_0 dense projections and BF16 vision weights, using Loom programs and tokenizer from ${loomUnbound.packageRepo}."
model["model"]["origin"] = {
    "kind": "hf",
    "repository": "${loomUnbound.repo}",
    "revision": "${loomUnbound.revision}",
}
model["model"]["license"] = "Mistral 5 Ecosystem Open-Weight License"
model_path.write_text(json.dumps(model, indent=2) + "\n")
PY

      cp -f ${./loom-unbound-convert.py} "$pkg/convert.py"
      if [[ ! -f "$pkg/parameter/model-experts.safetensors" || ! -f "$pkg/parameter/model.safetensors" || ! -f "$pkg/parameter/draft.safetensors" || ! -f "$pkg/parameter/draft-experts.safetensors" || ! -f "$pkg/parameter/vision.safetensors" ]]; then
        cd "$pkg"
        python3 convert.py "$src"
      fi
    '';
  };
  fetchLoom = name: model: pkgs.writeShellScriptBin name ''
    set -eu
    umask 077
    export HF_HUB_DISABLE_XET=1
    ${loom}/bin/loom-fetch huggingface:${model.repo}:${model.preset}@${model.revision} \
      --output="${modelRoot}/${baseNameOf model.repo}" --no-input "$@"
  '';
  pinLoomUnbound = pkgs.writeShellApplication {
    name = "pin-loom-unbound";
    runtimeInputs = [ pkgs.curl pkgs.coreutils ];
    text = ''
      for _ in {1..120}; do
        if curl -fsS --max-time 2 -X POST \
          http://127.0.0.1:${toString loomUnbound.port}/v1/models/pin \
          -H 'Content-Type: application/json' \
          -d '{"model":"${loomUnbound.id}","component":"primary"}' >/dev/null 2>&1; then
          exit 0
        fi
        sleep 1
      done
      echo "loom-unbound did not become ready to pin" >&2
      exit 1
    '';
  };
  prepareQwen = pkgs.writeShellScript "prepare-qwen" ''
    set -eu
    cd "${qwenDir}"
    ${pkgs.jq}/bin/jq '.presets.chat.execution += {
      context_capacity: ${toString qwen.contextWindow}, max_tokens: ${toString qwen.maxTokens}, rows: 1
    }' model.json > serve.json.tmp
    ${pkgs.coreutils}/bin/mv serve.json.tmp serve.json
  '';

  service = model: overrides: lib.recursiveUpdate {
    Unit = {
      Description = "Local inference for ${model.id}";
      StartLimitIntervalSec = 300;
      StartLimitBurst = 3;
    };
    Service = {
      Restart = "on-failure";
      RestartSec = 10;
      NoNewPrivileges = true;
      UMask = "0077";
    };
  } overrides;
  # Share each endpoint while its local listener is active.
  forward = name: model:
    let
      port = toString model.port;
      listener = if name == "qwen-image" then "qwen-image-proxy.socket" else "${name}.service";
    in
    lib.nameValuePair "${name}-tailnet" {
      Unit = {
        Description = "Share ${model.id} over Tailscale";
        PartOf = [ listener ];
        After = [ listener ];
      };
      Service = {
        ExecStart = "${config.services.tailscale.package}/bin/tailscale serve --https=${port} http://127.0.0.1:${port}";
        Restart = "always";
        RestartSec = 10;
      };
      Install.WantedBy = [ listener ];
    };
in
{
  hardware.amdgpu.opencl.enable = true;
  users.users.${user.name}.extraGroups = [ "render" "video" ];
  environment.systemPackages = with pkgs; [
    clinfo
    libva-utils
    rocmPackages.amdsmi
    rocmPackages.rocminfo
    loom
    (fetchLoom "loom-fetch-models" qwen)
    (fetchLoom "fetch-loom-nano" loomNano)
    fetchLoomUnbound
    fetchNano
    (fetchWeights "fetch-qwen-image" imageDir imageFiles)
  ];

  home-manager.users.${user.name}.systemd.user = {
    # Keep the public port available without starting sd-server at login.
    sockets.qwen-image-proxy = {
      Socket.ListenStream = "127.0.0.1:${toString image.port}";
      Install.WantedBy = [ "sockets.target" ];
    };

    services = lib.mapAttrs' forward (models // imageModels) // {
      qwen-image-proxy = {
        Unit = {
          Requires = [ "qwen-image.service" ];
          After = [ "qwen-image.service" ];
        };
        Service.ExecStart = "${pkgs.systemd}/lib/systemd/systemd-socket-proxyd --exit-idle-time=60s 127.0.0.1:${toString image.backendPort}";
      };

      qwen-image = service image {
        Unit = {
          ConditionPathExists = map imagePath imageFiles;
          StopWhenUnneeded = true;
        };
        Service = {
          WorkingDirectory = imageDir;
          # Queue the first connection until the backend accepts requests.
          ExecStartPost = "${pkgs.curl}/bin/curl -fsS --retry 30 --retry-connrefused --retry-delay 1 --output /dev/null http://127.0.0.1:${toString image.backendPort}/";
          ExecStart = lib.concatStringsSep " " [
            "${sd}/bin/sd-server --listen-ip 127.0.0.1 --listen-port ${toString image.backendPort}"
            "--cors-origins ${tailnetUrl}:${toString image.port}"
            "--diffusion-model ${imagePath image.diffusion} --vae ${imagePath image.vae}"
            "--llm ${imagePath image.encoder} --llm_vision ${imagePath image.vision}"
            # Leave headroom alongside Loom's fixed 1M-context allocation.
            "--backend vulkan0 --max-vram 20 --vae-tiling"
            "--sampling-method euler --cfg-scale 6"
            "--weight-residency-ttl 60"
          ];
        };
      };

      llama-nano = service nano {
        Unit = {
          ConditionPathExists = shards;
          # Serialize GPU allocations when switching inference services.
          Conflicts = [ "loom-qwen.service" ];
          After = [ "loom-qwen.service" ];
        };
        Service.ExecStart = lib.concatStringsSep " " [
          "${llama}/bin/llama-server --model ${builtins.head shards} --alias ${nano.id}"
          "--host 127.0.0.1 --port ${toString nano.port} --no-ui --jinja"
          "--ctx-size ${toString nano.contextWindow} --parallel 1 --gpu-layers all"
          "--load-mode none --lazy-mode off --fit off --cache-ram 2048"
          "--flash-attn on --ubatch-size 512"
          "--spec-type draft-mtp --spec-draft-n-max 2"
        ];
      };

      # Use the upstream Strix Halo preset unchanged, including its MTP head.
      loom-nano = service loomNano {
        Unit = {
          ConditionPathExists = "${loomNanoDir}/model.json";
          Conflicts = [ "llama-nano.service" "loom-qwen.service" ];
          After = [ "llama-nano.service" "loom-qwen.service" ];
        };
        Service.ExecStart = lib.concatStringsSep " " [
          "${loom}/bin/loom-serve --model=${loomNanoDir}"
          "--device=amdgpu://?completion_spin_ns=4294967295"
          "--pool_backing=fixed --listen=127.0.0.1:${toString loomNano.port}"
        ];
      };

      loom-qwen = service qwen {
        Install.WantedBy = [ "default.target" ];
        Unit.ConditionPathExists = "${qwenDir}/model.json";
        Service = {
          ExecStartPre = "${prepareQwen}";
          # Fixed backing avoids Loom's 31 GiB elastic allocation limit.
          ExecStart = "${loom}/bin/loom-serve --model=${qwenDir}/serve.json --device=amdgpu://?completion_spin_ns=4294967295 --pool_backing=fixed --listen=127.0.0.1:${toString qwen.port}";
        };
      };

      loom-unbound = service loomUnbound {
        Unit = {
          ConditionPathExists = [
            "${loomUnboundDir}/model.json"
            "${loomUnboundDir}/parameter/model.safetensors"
            "${loomUnboundDir}/parameter/model-experts.safetensors"
            "${loomUnboundDir}/parameter/draft.safetensors"
            "${loomUnboundDir}/parameter/draft-experts.safetensors"
            "${loomUnboundDir}/parameter/vision.safetensors"
          ];
          Conflicts = [ "llama-nano.service" "loom-nano.service" "loom-qwen.service" ];
          After = [ "llama-nano.service" "loom-nano.service" "loom-qwen.service" ];
        };
        Service = {
          ExecStart = lib.concatStringsSep " " [
            "${loom}/bin/loom-serve --model=${loomUnboundDir}"
            "--preset=${loomUnbound.preset}"
            "--device=amdgpu://?completion_spin_ns=4294967295"
            "--pool_backing=fixed --parameter_idle_ms=0 --workspace_idle_ms=0"
            "--listen=127.0.0.1:${toString loomUnbound.port}"
          ];
          ExecStartPost = "${pinLoomUnbound}/bin/pin-loom-unbound";
        };
      };
    };
  };
}
