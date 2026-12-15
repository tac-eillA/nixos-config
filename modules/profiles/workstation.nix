{ config, inputs, ... }:

{
  imports = [
    inputs."nix-flatpak".nixosModules.nix-flatpak
    inputs.home-manager.nixosModules.home-manager
    inputs.sops-nix.nixosModules.sops

    ../core
    ../desktop
    ../development/full.nix
    ../packages
    ../secrets/github.nix
    ./workstation-user.nix
  ];

  networking.networkmanager = {
    enable = true;
    # Let systemd-resolved arbitrate per-link DNS. This keeps the LAN resolver
    # as the default route while allowing Tailscale to install split-DNS routes
    # for MagicDNS without replacing /etc/resolv.conf through openresolv.
    dns = "systemd-resolved";
  };

  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 50;
  };

  systemd.oomd = {
    enable = true;
    enableUserSlices = true;
  };

  # Let the primary desktop user control Tailscale without sudo. This is used
  # by the desktop status applet.
  services.tailscale.extraSetFlags = [
    "--operator=${config.local.user.name}"
  ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "before-home-manager";
  };
}
