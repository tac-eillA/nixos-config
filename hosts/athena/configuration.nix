{ ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/profiles/workstation.nix
    ../../modules/graphics-amd.nix
  ];

  networking.hostName = "athena";

  # Plasma uses Canadian formats, so install the locale selected in plasma-localerc.
  i18n.extraLocales = [ "en_CA.UTF-8/UTF-8" ];
}
