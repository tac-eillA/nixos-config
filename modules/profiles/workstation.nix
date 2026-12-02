{
  inputs,
  pkgs,
  ...
}:

let
  user = import ../../lib/user.nix;
in
{
  imports = [
    inputs."nix-flatpak".nixosModules.nix-flatpak
    inputs.home-manager.nixosModules.home-manager

    ../core.nix
    ../desktop.nix
    ../hardware.nix
    ../packages.nix
    ../development-full.nix
    ../gaming.nix
    ../printing.nix
  ];

  services.tailscale = {
    enable = true;
    extraSetFlags = [ "--operator=${user.name}" ];
  };

  # Workstation memory tuning; kept out of core so servers can choose their own.
  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 50;
  };

  systemd.oomd = {
    enable = true;
    enableUserSlices = true;
  };

  users.users.${user.name} = {
    isNormalUser = true;
    description = user.fullName;
    home = user.homeDirectory;
    extraGroups = [ "wheel" "networkmanager" ];
    shell = pkgs.zsh;
  };

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "before-home-manager";
    # KDE rewrites ~/.gtkrc-2.0 at runtime, so the same backup name can already
    # exist on the next activation. Overwrite the stale backup instead of
    # aborting the whole Home Manager activation.
    overwriteBackup = true;
    sharedModules = [
      inputs.noctalia.homeModules.default
      inputs.plasma-manager.homeModules.plasma-manager
    ];
    users.${user.name} = import ../home;
  };
}
