{ config, lib, osConfig, pkgs, ... }:

let
  wallpaper = ../../img/wallpaper/oilPainting.jpg;
  stateDir = "${config.xdg.stateHome}/set-wallpaper";
  wallpaperStatePath = "${stateDir}/wallpaper";
  wallpaperUri = "file://${wallpaperStatePath}";

  # Use Blur My Shell's built-in preset so the extension owns the shader parameters.
  liquidGlass = {
    blur = true;
    pipeline = "pipeline_liquid_glass";
    pipeline-auto-mode = false;
    override-background = true;
  };

  shortcut = id: name: binding: command: { inherit id name binding command; };
  keybindings = [
    (shortcut "terminal" "Terminal" "<Super>Return" "ghostty")
    (shortcut "browser" "Firefox" "<Super>b" "firefox")
    (shortcut "browser2" "Helium" "<Super><Shift>b" "helium")
    (shortcut "t3code" "T3 Code" "<Super><Shift>c" "t3code-nightly")
    (shortcut "files" "Files" "<Super>e" "nautilus --new-window")
    (shortcut "vicinae" "Vicinae" "<Super>space" "vicinae toggle")
    (shortcut "display-settings" "Display settings" "<Super><Shift>m" "gnome-control-center display")
    (shortcut "wallpaper-settings" "Wallpaper settings" "<Super><Shift>w" "gnome-control-center background")
    (shortcut "lock" "Lock session" "<Super>escape" "loginctl lock-session")
    (shortcut "diagnostics" "Diagnostics" "<Super>d" "gnome-system-monitor")
  ];

  customKeybindingSettingsPath = id:
    "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom-${id}";

  customKeybindingSettings = lib.listToAttrs (
    map (keybinding: {
      name = customKeybindingSettingsPath keybinding.id;
      value = {
        inherit (keybinding) name binding command;
      };
    }) keybindings
  );

  setWallpaper = pkgs.writeShellApplication {
    name = "set-wallpaper";
    runtimeInputs = with pkgs; [ coreutils glib libnotify ];
    text = ''
      if [ "$#" -ne 1 ] || [ ! -f "$1" ]; then
        echo "usage: set-wallpaper WALLPAPER" >&2
        exit 2
      fi

      selected="$(realpath -- "$1")"
      state_dir=${lib.escapeShellArg stateDir}
      mkdir -p "$state_dir"
      ln -sfn -- "$selected" "$state_dir/wallpaper"
      gsettings set org.gnome.desktop.background picture-uri "file://$selected"
      gsettings set org.gnome.desktop.background picture-uri-dark "file://$selected"
      gsettings set org.gnome.desktop.interface color-scheme prefer-dark
      gsettings set org.gnome.desktop.interface gtk-theme Adwaita-dark
      notify-send "Wallpaper updated" "$(basename "$selected")"
    '';
  };
in
{
  home.packages = with pkgs; [
    libnotify
    setWallpaper
  ];

  home.pointerCursor = {
    enable = true;
    gtk.enable = true;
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

  programs.vicinae = {
    enable = true;
    systemd.enable = true;
  };

  systemd.user.services.tailscale-systray = {
    Unit = {
      Description = "Tailscale system tray";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
    };

    Service = {
      ExecStart = "${pkgs.tailscale}/bin/tailscale systray";
      Restart = "on-failure";
    };

    Install = {
      WantedBy = [ "graphical-session.target" ];
    };
  };

  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
      gtk-theme = "Adwaita-dark";
    };

    "org/gnome/desktop/background" = {
      picture-options = "zoom";
    };

    "org/gnome/mutter" = {
      dynamic-workspaces = false;
    };

    "org/gnome/shell" = {
      enabled-extensions = map (extension: extension.extensionUuid) (import ../desktop/extensions.nix {
        inherit pkgs;
        config = osConfig;
      });
      favorite-apps = [
        "firefox.desktop"
        "helium.desktop"
        "t3code-nightly.desktop"
        "com.mitchellh.ghostty.desktop"
        "dev.zed.Zed.desktop"
        "cider-2.desktop"
        "org.gnome.Nautilus.desktop"
      ];
    };

    "org/gnome/shell/extensions/caffeine".show-indicator = "always";

    # Keep blur active when GNOME switches to Power Saver.
    "org/gnome/shell/extensions/blur-my-shell".power-saver = false;
    "org/gnome/shell/extensions/blur-my-shell/panel" = liquidGlass // {
      static-blur = true;
    };
    "org/gnome/shell/extensions/blur-my-shell/dash-to-dock" = liquidGlass // {
      static-blur = true;
    };
    "org/gnome/shell/extensions/blur-my-shell/popup" = liquidGlass // {
      static-blur = false;
      blur-quick-settings = true;
      blur-calendar = true;
      blur-notifications = true;
    };
    "org/gnome/shell/extensions/blur-my-shell/overview" = {
      blur = true;
      pipeline = "pipeline_default";
      pipeline-auto-mode = false;
    };
    "org/gnome/shell/extensions/blur-my-shell/applications".blur = false;

    # GNOME normally uses Super+1 through Super+9 to launch favorite apps.
    # Release Super+1 through Super+5 for workspace navigation.
    "org/gnome/shell/keybindings" = {
      switch-to-application-1 = [ ];
      switch-to-application-2 = [ ];
      switch-to-application-3 = [ ];
      switch-to-application-4 = [ ];
      switch-to-application-5 = [ ];
    };

    "org/gnome/desktop/wm/preferences" = {
      num-workspaces = 5;
      focus-mode = "sloppy";
    };

    "org/gnome/desktop/wm/keybindings" = {
      close = [ "<Super>q" ];
      toggle-fullscreen = [ "<Super>f" ];
      switch-input-source = [ ];
      switch-input-source-backward = [ ];
      focus-left = [ "<Super>h" ];
      focus-down = [ "<Super>j" ];
      focus-up = [ "<Super>k" ];
      focus-right = [ "<Super>l" ];
      switch-to-workspace-1 = [ "<Super>1" ];
      switch-to-workspace-2 = [ "<Super>2" ];
      switch-to-workspace-3 = [ "<Super>3" ];
      switch-to-workspace-4 = [ "<Super>4" ];
      switch-to-workspace-5 = [ "<Super>5" ];
      move-to-workspace-1 = [ "<Super><Shift>1" ];
      move-to-workspace-2 = [ "<Super><Shift>2" ];
      move-to-workspace-3 = [ "<Super><Shift>3" ];
      move-to-workspace-4 = [ "<Super><Shift>4" ];
      move-to-workspace-5 = [ "<Super><Shift>5" ];
    };

    "org/gnome/settings-daemon/plugins/media-keys" = {
      custom-keybindings = map (keybinding: "/${customKeybindingSettingsPath keybinding.id}/") keybindings;
    };
  } // customKeybindingSettings;

  home.activation.seedWallpaper =
    lib.hm.dag.entryBetween [ "dconfSettings" ] [ "writeBoundary" ] ''
      # Home Manager resets formerly managed keys during dconfSettings.
      background=/org/gnome/desktop/background
      light_uri="$(${pkgs.dconf}/bin/dconf read "$background/picture-uri")"
      dark_uri="$(${pkgs.dconf}/bin/dconf read "$background/picture-uri-dark")"
      state_dir=${lib.escapeShellArg stateDir}
      wallpaper_link="$state_dir/wallpaper"
      # Preserve the previous selection on the first activation after the rename.
      legacy_wallpaper=${lib.escapeShellArg "${config.xdg.stateHome}/scylla-theme/wallpaper"}

      if [ ! -e "$wallpaper_link" ] && [ ! -L "$wallpaper_link" ]; then
        run ${pkgs.coreutils}/bin/mkdir -p "$state_dir"
        if [ -L "$legacy_wallpaper" ]; then
          run ${pkgs.coreutils}/bin/mv -nT -- "$legacy_wallpaper" "$wallpaper_link"
        else
          run ${pkgs.coreutils}/bin/ln -s -- "${wallpaper}" "$wallpaper_link"
        fi
      fi
    '';

  home.activation.restoreWallpaper = lib.hm.dag.entryAfter [ "dconfSettings" ] ''
    # Seed new profiles and restore the selection only if cleanup cleared it.
    seed_uri() {
      if [[ -z "$(${pkgs.dconf}/bin/dconf read "$1")" ]]; then
        local -a session=()
        if [[ ! -v DBUS_SESSION_BUS_ADDRESS ]]; then
          session=(${pkgs.dbus}/bin/dbus-run-session
            --dbus-daemon=${pkgs.dbus}/bin/dbus-daemon
            --config-file=${pkgs.dbus}/share/dbus-1/session.conf --)
        fi
        run "''${session[@]}" ${pkgs.dconf}/bin/dconf write "$1" "$2"
      fi
    }
    default_uri=${lib.escapeShellArg (toString (lib.hm.gvariant.mkString wallpaperUri))}
    seed_uri "$background/picture-uri" "''${light_uri:-$default_uri}"
    seed_uri "$background/picture-uri-dark" "''${dark_uri:-$default_uri}"
  '';
}
