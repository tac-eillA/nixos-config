{ lib, osConfig, pkgs, ... }:

let
  inherit (import ../development/local-models.nix) models tailnetUrl;
  isPythia = osConfig.networking.hostName == "pythia";
  endpoint =
    if isPythia
    then "http://127.0.0.1"
    else tailnetUrl;
  provider = _: model: {
    api = "openai-completions";
    baseUrl = "${endpoint}:${toString model.port}/v1";
    apiKey = "local";
    compat = {
      supportsStore = false;
      supportsDeveloperRole = false;
      maxTokensField = "max_tokens";
    };
    models = [ (model.pi // {
      inherit (model) id contextWindow maxTokens;
    }) ];
  };
in
{
  programs.pi-coding-agent = {
    enable = true;
    # Allow Pi to save interactive preferences alongside declared settings.
    mutableSettings = true;

    extraPackages = [
      pkgs.nodejs_24
      pkgs.libnotify
    ];

    models.providers = lib.mapAttrs provider models;

    settings = {
      theme = "system";
      packages = [
        "npm:pi-diff-review@0.1.31"
        "npm:pi-desktop-notifications@0.1.1"
        "npm:pi-subagents@0.90.0"
        "npm:pi-powerline-footer@0.22.0"
      ];
      defaultProvider = "loom-qwen";
      defaultModel = models.loom-qwen.id;
    };
  };
}
