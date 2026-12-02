{
  pkgs,
  ...
}:

{
  imports = [
    ../core.nix
    ../development.nix
  ];

  services.tailscale.enable = true;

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
