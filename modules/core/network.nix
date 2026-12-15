{ ... }:

{
  networking.firewall.enable = true;

  services.resolved.enable = true;
  services.tailscale.enable = true;

  time.timeZone = "America/Vancouver";
  i18n.defaultLocale = "en_US.UTF-8";
}
