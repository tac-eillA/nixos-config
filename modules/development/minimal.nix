{ pkgs, ... }:

{
  programs.git = {
    enable = true;
    package = pkgs.gitFull;
  };

  environment.systemPackages = with pkgs; [
    gh
    wget
    neovim
    openssl
    libargon2
    mosh
    tmux
    bitwarden-cli
  ];
}
