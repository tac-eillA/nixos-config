{ config, inputs, ... }:

{
  imports = [
    inputs."nix-flatpak".nixosModules.nix-flatpak
    inputs.home-manager.nixosModules.home-manager

    ../core
    ../features/appimage.nix
    ../features/audio.nix
    ../features/desktop.nix
    ../features/development/full.nix
    ../features/firmware.nix
    ../features/gaming.nix
    ../features/printing.nix
    ../features/tailscale.nix
    ./workstation-user.nix
  ];

  services.tailscale.extraSetFlags = [
    "--operator=${config.scylla.user.name}"
  ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "before-home-manager";
    sharedModules = [
      inputs.noctalia.homeModules.default
      inputs.plasma-manager.homeModules.plasma-manager
    ];
  };
}
