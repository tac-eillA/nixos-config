# Both the system packages and the user's enabled UUIDs come from this list.
{ pkgs, config }: with pkgs.gnomeExtensions; [
  appindicator
  (blur-my-shell.overrideAttrs {
    # Halve the dark tint over Liquid Glass on the panel, dock and popups.
    postPatch = ''
      sed -i -E '/(dark-panel|dark-dash|bms-popup-surface-dark .*bms-popup-blur-target).*\{/,/^}/s/rgba\(30, 30, 33, 0\.5\)/rgba(30, 30, 33, 0.25)/g' stylesheet.css
    '';
  })
  caffeine
  clipboard-indicator
  extension-list
  tiling-assistant
] ++ pkgs.lib.optional config.services.nordvpn.enable nordvpn-quick-toggle
