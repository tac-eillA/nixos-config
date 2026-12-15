{ ... }:

let
  palette = import ./palette.nix;
in
{
  xdg.configFile."ghostty/config.ghostty".text = ''
    # Catppuccin Mocha OLED
    background = #${palette.base}
    foreground = #${palette.text}
    cursor-color = #${palette.rosewater}
    cursor-text = #${palette.base}
    selection-background = #${palette.surface0}
    selection-foreground = #${palette.text}

    palette = 0=#${palette.base}
    palette = 1=#${palette.red}
    palette = 2=#${palette.green}
    palette = 3=#${palette.yellow}
    palette = 4=#${palette.blue}
    palette = 5=#${palette.pink}
    palette = 6=#${palette.teal}
    palette = 7=#${palette.subtext0}
    palette = 8=#${palette.overlay0}
    palette = 9=#${palette.red}
    palette = 10=#${palette.green}
    palette = 11=#${palette.yellow}
    palette = 12=#${palette.blue}
    palette = 13=#${palette.pink}
    palette = 14=#${palette.teal}
    palette = 15=#${palette.text}

    window-padding-x = 10
    window-padding-y = 8
    window-padding-balance = true
    window-decoration = none
    background-opacity = 1
  '';
}
