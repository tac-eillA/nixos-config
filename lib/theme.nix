# Shared Catppuccin palette and wallpaper so every tool uses one source of
# truth. This is plain data, not a NixOS module: import it and interpolate.
{
  wallpaper = ../img/wallpaper/oilPainting.jpg;

  palette = {
    base = "000000";
    mantle = "11111b";
    surface0 = "45475a";
    surface1 = "313244";
    overlay0 = "585b70";
    overlay1 = "6c7086";
    text = "cdd6f4";
    subtext0 = "bac2de";
    rosewater = "f5e0dc";
    red = "f38ba8";
    green = "a6e3a1";
    yellow = "f9e2af";
    peach = "fab387";
    blue = "89b4fa";
    mauve = "cba6f7";
    pink = "f5c2e7";
    teal = "94e2d5";
  };
}
