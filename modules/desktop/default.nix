{ ... }:

{
  imports = [
    ./fonts.nix
    ./gaming.nix
    ./gnome.nix
    ./login.nix
    ./peripherals.nix
    ./printing.nix
    ./video.nix
  ];

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };
}
