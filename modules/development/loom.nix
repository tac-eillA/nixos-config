{ config, lib, pkgs, ... }:

let
  loom = pkgs.callPackage ../packages/loom.nix { };
  user = config.local.user;
  modelRoot = "${config.users.users.${user.name}.home}/.local/share/pythia/models";
  inherit (import ./loom-models.nix) models context maxTokens;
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
  # Foreground Serve rules disappear when their user units stop.
  forward = name: model:
    let
      port = toString model.port;
    in
    lib.nameValuePair "loom-${name}-tailnet" {
      Unit = {
        Description = "Share ${model.id} over Tailscale";
        PartOf = [ "loom-${name}.service" ];
        After = [ "loom-${name}.service" ];
      };
      Service = {
        ExecStart = "${config.services.tailscale.package}/bin/tailscale serve --https=${port} http://127.0.0.1:${port}";
        Restart = "always";
        RestartSec = 10;
      };
      Install.WantedBy = [ "default.target" "loom-${name}.service" ];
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
  home-manager.users.${user.name}.systemd.user.services =
    lib.mapAttrs' service models // lib.mapAttrs' forward models;
}
