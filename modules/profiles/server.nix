{ pkgs, ... }:

{
  imports = [
    ../core
    ../features/development/minimal.nix
    ../features/tailscale.nix
  ];

  virtualisation.podman = {
    enable = true;
    defaultNetwork.settings.dns_enabled = true;
  };

  services.openssh = {
    enable = true;
    openFirewall = true;
    settings.PermitRootLogin = "no";
  };

  environment.systemPackages = [ pkgs.podman-compose ];
}
