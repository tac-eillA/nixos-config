# Both the system packages and the user's enabled UUIDs come from this list.
{ pkgs, config }: with pkgs.gnomeExtensions; [
  appindicator
  blur-my-shell
  caffeine
  clipboard-indicator
  extension-list
  tiling-assistant
] ++ pkgs.lib.optional config.services.nordvpn.enable nordvpn-quick-toggle
