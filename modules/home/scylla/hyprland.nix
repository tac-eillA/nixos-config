{ ... }:

let
  wallpaper = builtins.path {
    path = ../../../img/wallpaper/oilPainting.jpg;
    name = "oilPainting.jpg";
  };
in
{
  # Start Hyprland user services only in the Hyprland session.
  wayland.systemd.target = "hyprland-session.target";

  wayland.windowManager.hyprland = {
    enable = true;
    package = null;
    portalPackage = null;
    configType = "hyprlang";

    settings = {
      "$mod" = "SUPER";

      monitor = [ ",preferred,auto,1" ];

      env = [
        "XCURSOR_THEME,Bibata-Modern-Classic"
        "XCURSOR_SIZE,24"
        "HYPRCURSOR_THEME,Bibata-Modern-Classic"
        "HYPRCURSOR_SIZE,24"
      ];

      # Start Noctalia only in the Hyprland session.
      exec-once = [ "noctalia" ];

      general = {
        gaps_in = 5;
        gaps_out = 10;
        border_size = 2;
        "col.active_border" = "rgba(89b4faff) rgba(cba6f7ff) 45deg";
        "col.inactive_border" = "rgba(45475aaa)";
        layout = "dwindle";
      };

      decoration = {
        rounding = 8;
        active_opacity = 1.0;
        inactive_opacity = 0.95;
        blur = {
          enabled = true;
          size = 4;
          passes = 2;
        };
        shadow = {
          enabled = true;
          range = 12;
          render_power = 3;
          color = "rgba(00000055)";
        };
      };

      animations.enabled = true;
      dwindle.preserve_split = true;

      misc = {
        disable_hyprland_logo = true;
        force_default_wallpaper = 0;
      };

      input = {
        kb_layout = "us";
        follow_mouse = 1;
        touchpad.natural_scroll = true;
      };

      bind = [
        "$mod, Return, exec, ghostty"
        "$mod, B, exec, firefox"
        "$mod, E, exec, dolphin"
        "$mod, SPACE, exec, noctalia msg panel-toggle launcher"
        "$mod, Q, killactive"
        "$mod, F, fullscreen, 0"
        "$mod, H, movefocus, l"
        "$mod, J, movefocus, d"
        "$mod, K, movefocus, u"
        "$mod, L, movefocus, r"
        "$mod, 1, workspace, 1"
        "$mod, 2, workspace, 2"
        "$mod, 3, workspace, 3"
        "$mod, 4, workspace, 4"
        "$mod, 5, workspace, 5"
        "$mod SHIFT, 1, movetoworkspace, 1"
        "$mod SHIFT, 2, movetoworkspace, 2"
        "$mod SHIFT, 3, movetoworkspace, 3"
        "$mod SHIFT, 4, movetoworkspace, 4"
        "$mod SHIFT, 5, movetoworkspace, 5"
        "$mod, ESCAPE, exec, noctalia msg session lock"
      ];
    };
  };

  programs.noctalia = {
    enable = true;
    # Hyprland starts Noctalia from exec-once. Do not start a user service.
    systemd.enable = false;

    settings = {
      theme = {
        mode = "dark";
        source = "builtin";
        builtin = "Catppuccin";
      };

      wallpaper = {
        enabled = true;
        default.path = toString wallpaper;
      };

      lockscreen = {
        enabled = true;
        blurred_desktop = false;
        lock_before_suspend = true;
        wallpaper = toString wallpaper;
      };

      idle.behavior = {
        lock = {
          timeout = 300;
          action = "lock";
          enabled = true;
        };
        "screen-off" = {
          timeout = 600;
          action = "screen_off";
          enabled = true;
        };
      };
    };
  };

  services.hyprpolkitagent.enable = true;
  services.tailscale-systray.enable = true;
}
