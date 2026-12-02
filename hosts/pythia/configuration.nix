{ ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/profiles/workstation.nix
    ../../modules/graphics-amd.nix
    ../../modules/sunshine.nix
  ];

  networking.hostName = "pythia";
}
