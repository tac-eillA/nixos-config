{ pkgs, ... }:

let
  wallpaper = ../../img/wallpaper/oilPainting.jpg;
  sddmThemeConfig = pkgs.writeTextDir "share/sddm/themes/breeze/theme.conf.user" ''
    [General]
    background=${wallpaper}
  '';
in
{
  services.xserver.enable = true;

  services.displayManager = {
    defaultSession = "plasma";
    sddm = {
      enable = true;
      theme = "breeze";
      wayland = {
        enable = true;
        compositor = "kwin";
      };
    };
  };

  services.desktopManager.plasma6.enable = true;
  programs.hyprland.enable = true;

  xdg.portal.enable = true;
  xdg.portal.xdgOpenUsePortal = true;

  services.power-profiles-daemon.enable = true;

  environment.systemPackages = with pkgs; [
    bibata-cursors
    sddmThemeConfig
    kdePackages.ark
    kdePackages.dolphin
    kdePackages.gwenview
    kdePackages.spectacle
  ];
}
