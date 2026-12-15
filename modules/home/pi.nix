{ pkgs, ... }:

{
  programs.pi-coding-agent = {
    enable = true;
    # Allow Pi to save interactive preferences alongside declared settings.
    mutableSettings = true;

    extraPackages = [
      pkgs.nodejs_24
      pkgs.libnotify
    ];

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
