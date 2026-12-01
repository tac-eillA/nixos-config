{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    vial
    opentabletdriver
    cider-2
    fastfetch
    gparted
    ffmpeg
    streamrip
    wireshark
  ];
}
