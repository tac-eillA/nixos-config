{ ... }:

let
  user = import ../../lib/user.nix;
in
{
  imports = [
    ./desktop.nix
    ./git.nix
    ./hyprland.nix
    ./neovim.nix
    ./shell.nix
  ];

  home = {
    username = user.name;
    homeDirectory = user.homeDirectory;
    stateVersion = "26.11";
    sessionVariables = {
      EDITOR = "nvim";
      VISUAL = "nvim";
    };
  };

  programs.home-manager.enable = true;
}
