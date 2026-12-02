{
  pkgs,
  ...
}:

{
  services.printing = {
    enable = true;
    drivers = with pkgs; [
      cups-filters
      cups-browsed
    ];
  };

  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  # Avahi owns mDNS here; running resolved's mDNS responder too is unreliable.
  services.resolved.settings.Resolve.MulticastDNS = false;

  services.ipp-usb.enable = true;

  hardware.sane = {
    enable = true;
    extraBackends = with pkgs; [ sane-airscan ];
    disabledDefaultBackends = [ "escl" ];
  };

  environment.systemPackages = with pkgs; [
    system-config-printer
    simple-scan
  ];
}
