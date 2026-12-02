{
  pkgs,
  ...
}:

let
  theme = import ../lib/theme.nix;
  sddmThemeConfig = pkgs.writeTextDir "share/sddm/themes/breeze/theme.conf.user" ''
    [General]
    background=${theme.wallpaper}
  '';
in
{
  fonts = {
    fontDir.enable = true;
    packages = with pkgs; [
      # Nerd Fonts
      maple-mono.NF
      nerd-fonts.jetbrains-mono
      nerd-fonts.roboto-mono
      nerd-fonts.symbols-only

      # Normal Fonts
      noto-fonts
      noto-fonts-color-emoji
    ];
    fontconfig = {
      enable = true;
      antialias = true;
      defaultFonts = {
        monospace = [
          "JetBrainsMono Nerd Font"
          "Maple Mono NF"
          "Noto Mono"
          "DejaVu Sans Mono" # Default
        ];
        sansSerif = [
          "Noto Sans"
          "DejaVu Sans" # Default
        ];
        serif = [
          "Noto Serif"
          "DejaVu Serif" # Default
        ];
        emoji = [ "Noto Color Emoji" ];
      };
    };
  };

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  services.xserver.enable = true;

  # SDDM inherits this stack. Use passwords for login while retaining fprintd elsewhere.
  security.pam.services.login.fprintAuth = false;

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
