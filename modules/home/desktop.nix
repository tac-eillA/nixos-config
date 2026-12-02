{
  pkgs,
  ...
}:

let
  theme = import ../../lib/theme.nix;
  wallpaper = theme.wallpaper;
in
{
  home.pointerCursor = {
    enable = true;
    gtk.enable = true;
    hyprcursor.enable = true;
    x11.enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Classic";
    size = 24;
  };

  gtk = {
    enable = true;
    theme = {
      name = "Adwaita-dark";
      package = pkgs.gtk3;
    };
    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.papirus-icon-theme;
    };
  };

  programs.plasma = {
    enable = true;

    # Interpolation retains the wallpaper's store reference through plasma-manager's toString.
    workspace.wallpaper = "${wallpaper}";
    kscreenlocker.appearance.wallpaper = "${wallpaper}";

    krunner.shortcuts.launch = [
      "Meta+Space"
      "Alt+Space"
      "Alt+F2"
      "Search"
    ];

    configFile = {
      # Set only the count so existing desktop UUIDs and their tiling layouts survive.
      kwinrc.Desktops = {
        Number = 5;
        Rows = 1;
      };
      kscreenlockerrc."Greeter/Wallpaper/org.kde.image/General".PreviewImage = "${wallpaper}";
    };

    shortcuts = {
      "services/com.mitchellh.ghostty.desktop"._launch = "Meta+Return";
      "services/firefox.desktop"._launch = "Meta+B";
      "services/org.kde.dolphin.desktop"._launch = "Meta+E";

      # Release conflicting defaults while retaining their hardware-key alternatives.
      "services/org.kde.plasma-systemmonitor.desktop"._launch = [ ];
      org_kde_powerdevil.powerProfile = "Battery";
      ksmserver."Lock Session" = [
        "Screensaver"
        "Meta+Esc"
      ];

      ActivityManager."manage activities" = [ ];
      plasmashell = {
        "manage activities" = [ ];
        "activate task manager entry 1" = [ ];
        "activate task manager entry 2" = [ ];
        "activate task manager entry 3" = [ ];
        "activate task manager entry 4" = [ ];
        "activate task manager entry 5" = [ ];
      };

      kwin = {
        "Window Close" = [
          "Meta+Q"
          "Alt+F4"
        ];
        "Window Fullscreen" = "Meta+F";

        "Switch Window Left" = "Meta+H";
        "Switch Window Down" = "Meta+J";
        "Switch Window Up" = "Meta+K";
        "Switch Window Right" = "Meta+L";

        "Switch to Desktop 1" = "Meta+1";
        "Switch to Desktop 2" = "Meta+2";
        "Switch to Desktop 3" = "Meta+3";
        "Switch to Desktop 4" = "Meta+4";
        "Switch to Desktop 5" = "Meta+5";

        "Window to Desktop 1" = "Meta+Shift+1";
        "Window to Desktop 2" = "Meta+Shift+2";
        "Window to Desktop 3" = "Meta+Shift+3";
        "Window to Desktop 4" = "Meta+Shift+4";
        "Window to Desktop 5" = "Meta+Shift+5";
      };
    };
  };
}
