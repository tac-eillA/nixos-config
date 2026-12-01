{ ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/profiles/workstation.nix
    ../../modules/features/sunshine.nix
  ];

  networking.hostName = "pythia";
}
