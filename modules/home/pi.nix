{ lib, osConfig, pkgs, ... }:

let
  inherit (import ../development/loom-models.nix) models context maxTokens;
  endpoint =
    if osConfig.networking.hostName == "pythia"
    then "http://127.0.0.1"
    else "https://pythia.snow-scylla.ts.net";
  provider = name: model: lib.nameValuePair "loom-${name}" {
    api = "openai-completions";
    baseUrl = "${endpoint}:${toString model.port}/v1";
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
  programs.pi-coding-agent = {
    enable = true;
    # Allow Pi to save interactive preferences alongside declared settings.
    mutableSettings = true;

    extraPackages = [
      pkgs.nodejs_24
      pkgs.libnotify
    ];

    models.providers = lib.mapAttrs' provider models;

    settings = {
      theme = "system";
      packages = [
        "npm:pi-diff-review@0.1.31"
        "npm:pi-desktop-notifications@0.1.1"
        "npm:pi-subagents@0.90.0"
        "npm:pi-powerline-footer@0.22.0"
      ];
    };
  };
}
