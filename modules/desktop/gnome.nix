{ pkgs, ... }:

{
  services.desktopManager.gnome.enable = true;
  services.gvfs.package = pkgs.gvfs;

  xdg.mime.defaultApplications = {
    "inode/directory" = "org.gnome.Nautilus.desktop";
    "text/html" = "firefox.desktop";
    "application/xhtml+xml" = "firefox.desktop";
    "x-scheme-handler/http" = "firefox.desktop";
    "x-scheme-handler/https" = "firefox.desktop";
  };

  environment.gnome.excludePackages = with pkgs; [
    epiphany
    gnome-console
    gnome-music
    gnome-text-editor
    gnome-tour
    showtime
  ];

  xdg.portal = {
    config.gnome.default = [ "gnome" "gtk" ];
    config.gnome."org.freedesktop.impl.portal.Secret" = [ "gnome-keyring" ];
  };

  environment.systemPackages = with pkgs; [
    # PaperWM remains available for manual selection.
    gnomeExtensions.paperwm
    imv
    xarchiver
  ] ++ import ./extensions.nix pkgs;

  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    MOZ_ENABLE_WAYLAND = "1";
  };
}
