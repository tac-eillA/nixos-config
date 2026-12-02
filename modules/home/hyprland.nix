{
  lib,
  ...
}:

let
  inherit (lib.generators) mkLuaInline;

  theme = import ../../lib/theme.nix;
  p = theme.palette;
in
{
  # Start Hyprland user services only in the Hyprland session.
  wayland.systemd.target = "hyprland-session.target";

  wayland.windowManager.hyprland = {
    enable = true;
    package = null;
    portalPackage = null;
    configType = "lua";

    settings = {
      mod = {
        _var = "SUPER";
      };

      monitor = {
        output = "";
        mode = "preferred";
        position = "auto";
        scale = 1;
      };

      env = [
        { _args = [ "XCURSOR_THEME" "Bibata-Modern-Classic" ]; }
        { _args = [ "XCURSOR_SIZE" "24" ]; }
        { _args = [ "HYPRCURSOR_THEME" "Bibata-Modern-Classic" ]; }
        { _args = [ "HYPRCURSOR_SIZE" "24" ]; }
      ];

      config = {
        general = {
          gaps_in = 5;
          gaps_out = 10;
          border_size = 2;
          col = {
            active_border = {
              colors = [
                "rgba(${p.blue}ff)"
                "rgba(${p.mauve}ff)"
              ];
              angle = 45;
            };
            inactive_border = "rgba(${p.surface0}aa)";
          };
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
            color = "rgba(${p.base}55)";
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
      };

      bind =
        [
          {
            _args = [
              (mkLuaInline ''mod .. " + Return"'')
              (mkLuaInline ''hl.dsp.exec_cmd("ghostty")'')
            ];
          }
          {
            _args = [
              (mkLuaInline ''mod .. " + B"'')
              (mkLuaInline ''hl.dsp.exec_cmd("firefox")'')
            ];
          }
          {
            _args = [
              (mkLuaInline ''mod .. " + E"'')
              (mkLuaInline ''hl.dsp.exec_cmd("dolphin")'')
            ];
          }
          {
            _args = [
              (mkLuaInline ''mod .. " + SPACE"'')
              (mkLuaInline ''hl.dsp.exec_cmd("noctalia msg panel-toggle launcher")'')
            ];
          }
          {
            _args = [
              (mkLuaInline ''mod .. " + Q"'')
              (mkLuaInline "hl.dsp.window.close()")
            ];
          }
          {
            _args = [
              (mkLuaInline ''mod .. " + F"'')
              (mkLuaInline "hl.dsp.window.fullscreen()")
            ];
          }
          {
            _args = [
              (mkLuaInline ''mod .. " + H"'')
              (mkLuaInline ''hl.dsp.focus({ direction = "left" })'')
            ];
          }
          {
            _args = [
              (mkLuaInline ''mod .. " + J"'')
              (mkLuaInline ''hl.dsp.focus({ direction = "down" })'')
            ];
          }
          {
            _args = [
              (mkLuaInline ''mod .. " + K"'')
              (mkLuaInline ''hl.dsp.focus({ direction = "up" })'')
            ];
          }
          {
            _args = [
              (mkLuaInline ''mod .. " + L"'')
              (mkLuaInline ''hl.dsp.focus({ direction = "right" })'')
            ];
          }
          {
            _args = [
              (mkLuaInline ''mod .. " + ESCAPE"'')
              (mkLuaInline ''hl.dsp.exec_cmd("noctalia msg session lock")'')
            ];
          }
        ]
        ++ lib.concatMap
          (
            i: [
              {
                _args = [
                  (mkLuaInline ''mod .. " + ${toString i}"'')
                  (mkLuaInline "hl.dsp.focus({ workspace = ${toString i} })")
                ];
              }
              {
                _args = [
                  (mkLuaInline ''mod .. " + SHIFT + ${toString i}"'')
                  (mkLuaInline "hl.dsp.window.move({ workspace = ${toString i} })")
                ];
              }
            ]
          )
          [
            1
            2
            3
            4
            5
          ];
    };
  };

  programs.noctalia = {
    enable = true;
    # Attach Noctalia to the Hyprland systemd session so it starts with
    # hyprland-session.target and is restarted if it crashes.
    systemd.enable = true;

    settings = {
      theme = {
        mode = "dark";
        source = "builtin";
        builtin = "Catppuccin";
      };

      wallpaper = {
        enabled = true;
        default.path = "${theme.wallpaper}";
      };

      lockscreen = {
        enabled = true;
        blurred_desktop = false;
        lock_before_suspend = true;
        wallpaper = "${theme.wallpaper}";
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
