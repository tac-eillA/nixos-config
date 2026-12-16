{ pkgs, ... }:

{
  programs.git = {
    enable = true;
    package = pkgs.gitFull;
  };

  environment.systemPackages = with pkgs; [
    wget
    openssl
    libargon2
    mosh
    bitwarden-cli
  ];
}
