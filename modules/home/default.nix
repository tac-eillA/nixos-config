{ osConfig, ... }:

{
  imports = [
    ./git.nix
    ./gnome.nix
    ./ghostty.nix
    ./neovim.nix
    ./pi.nix
    ./update-apps.nix
    ./tmux.nix
    ./zsh.nix
  ];

  home = {
    username = osConfig.local.user.name;
    homeDirectory = osConfig.users.users.${osConfig.local.user.name}.home;
    stateVersion = "26.11";
  };

  programs.home-manager.enable = true;
}
