{ pkgs, ... }:

{
  programs.firefox = {
    enable = true;

    preferences = {
      "browser.tabs.unloadOnLowMemory" = true;
      "dom.ipc.processCount" = 6;
    };
  };

  # Google Chrome provides WebSerial for the Vial web application.
  environment.systemPackages = [ pkgs.google-chrome ];
}
