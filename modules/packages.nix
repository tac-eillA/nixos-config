{
  pkgs,
  ...
}:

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

    # Google Chrome provides WebSerial for the Vial web application.
    google-chrome
  ];

  programs.firefox = {
    enable = true;

    preferences = {
      "browser.tabs.unloadOnLowMemory" = true;
      "dom.ipc.processCount" = 6;
    };
  };

  services.flatpak = {
    enable = true;

    packages = [
      "com.bitwarden.desktop"
      "org.blender.Blender"
      "org.godotengine.Godot"
      "org.kicad.KiCad"
      "org.kde.krita"
      "com.obsproject.Studio"
      "org.qbittorrent.qBittorrent"
      "com.github.johnfactotum.Foliate"
      "com.github.wwmm.easyeffects"
      "com.calibre_ebook.calibre"
      "io.mpv.Mpv"
      "org.libreoffice.LibreOffice"
      "com.moonlight_stream.Moonlight"
    ];
  };
}
