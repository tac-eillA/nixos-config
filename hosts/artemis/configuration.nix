{ ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/profiles/workstation.nix
    ../../modules/graphics-nvidia.nix
  ];

  networking.hostName = "artemis";
}
