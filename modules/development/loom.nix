{ config, lib, pkgs, ... }:

let
  loom = pkgs.callPackage ../packages/loom.nix { };
  user = config.local.user;
  modelRoot = "${config.users.users.${user.name}.home}/.local/share/pythia/models";
  models = {
    inkling = {
      id = "Inkling-2-Mini";
      repo = "unsloth-Inkling-2-Mini-loom";
      revision = "d46af6580aedf78ceb101ab167c3fa1f644dabb1";
      port = 18551;
      flags = "--pool_backing=elastic --memory_bytes=29gib";
    };
    qwen = {
      id = "Qwen/Qwen4-35B-A3B";
      repo = "Qwen-Qwen4-35B-A3B-loom";
      revision = "b3db17de10560f6b5001dbe9f8297e15a4773de3";
      port = 18552;
      # Loom caps elastic allocations at the 31 GiB visible to Linux.
      # Fixed backing lets Qwen use the 96 GiB reserved by the firmware.
      flags = "--pool_backing=fixed";
    };
  };
  context = 32768;
  maxTokens = 8192;
  fetchModels = pkgs.writeShellScriptBin "loom-fetch-models" ''
    set -eu
    umask 077
    export HF_HUB_DISABLE_XET=1
    ${lib.concatMapStringsSep "\n" (model: ''
      ${loom}/bin/loom-fetch huggingface:loom-fun/${model.repo}:chat@${model.revision} \
        --output="${modelRoot}/${model.repo}" --no-input
    '') (builtins.attrValues models)}
  '';
  service = name: model:
    let
      dir = "${modelRoot}/${model.repo}";
      prepare = pkgs.writeShellScript "prepare-${name}" ''
        set -eu
        cd "${dir}"
        ${pkgs.jq}/bin/jq '.presets.chat.execution += {
          context_capacity: ${toString context}, max_tokens: ${toString maxTokens}, rows: 1
        }' model.json > serve.json.tmp
        ${pkgs.coreutils}/bin/mv serve.json.tmp serve.json
      '';
    in
    lib.nameValuePair "loom-${name}" {
      Unit = {
        Description = "Loom inference for ${model.id}";
        ConditionPathExists = "${dir}/model.json";
        StartLimitIntervalSec = 300;
        StartLimitBurst = 3;
      };
      Service = {
        ExecStartPre = "${prepare}";
        ExecStart = "${loom}/bin/loom-serve --model=${dir}/serve.json --device=amdgpu://?completion_spin_ns=4294967295 ${model.flags} --listen=127.0.0.1:${toString model.port}";
        Restart = "on-failure";
        RestartSec = 10;
        NoNewPrivileges = true;
        UMask = "0077";
      };
      Install.WantedBy = [ "default.target" ];
    };
  provider = name: model: lib.nameValuePair "loom-${name}" {
    api = "openai-completions";
    baseUrl = "http://127.0.0.1:${toString model.port}/v1";
    apiKey = "local";
    compat = {
      supportsStore = false;
      supportsDeveloperRole = false;
      maxTokensField = "max_tokens";
    };
    models = [{
      inherit (model) id;
      inherit maxTokens;
      contextWindow = context;
      samplingParams.chat_template_kwargs.enable_thinking = false;
    }];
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
    fetchModels
  ];
  home-manager.users.${user.name} = {
    systemd.user.services = lib.mapAttrs' service models;
    programs.pi-coding-agent.models.providers = lib.mapAttrs' provider models;
  };
}
