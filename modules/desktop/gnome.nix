{ lib, pkgs, ... }:

let
  directory = ../../img/wallpaper;
  images = lib.filterAttrs
    (name: type: type == "regular" && builtins.match ".*\\.(jpe?g|png|webp)" (lib.toLower name) != null)
    (builtins.readDir directory);

  # Keep picker URIs stable when the collection or a file's contents change.
  backgrounds = pkgs.linkFarm "workstation-backgrounds" (lib.mapAttrs' (name: _:
    lib.nameValuePair "share/backgrounds/workstation/${name}" "${directory}/${name}"
  ) images);
  title = name: lib.concatStringsSep "." (lib.init (lib.splitString "." name));
  gallery = pkgs.writeTextFile {
    name = "workstation-background-gallery";
    destination = "/share/gnome-background-properties/workstation.xml";
    text = ''
      <?xml version="1.0" encoding="UTF-8"?>
      <!DOCTYPE wallpapers SYSTEM "gnome-wp-list.dtd">
      <wallpapers>
      ${lib.concatMapStringsSep "\n" (name: ''
        <wallpaper deleted="false">
          <name>${lib.escapeXML (title name)}</name>
          <filename>/run/current-system/sw/share/backgrounds/workstation/${lib.escapeXML name}</filename>
          <options>zoom</options>
        </wallpaper>
      '') (builtins.attrNames images)}
      </wallpapers>
    '';
  };
in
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
    backgrounds
    gallery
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
