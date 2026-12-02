{
  config,
  pkgs,
  ...
}:

let
  user = import ../lib/user.nix;
  tailscaleInterface = config.services.tailscale.interfaceName;
  lockRemoteSession = pkgs.writeShellApplication {
    name = "lock-remote-session";
    runtimeInputs = [ pkgs.coreutils pkgs.systemd ];
    text = ''
      sleep 2
      loginctl lock-session
    '';
  };
in
{
  services.displayManager.autoLogin = {
    enable = true;
    user = user.name;
  };

  services.sunshine = {
    enable = true;
    autoStart = true;
    capSysAdmin = true;
    openFirewall = false;
    settings = {
      sunshine_name = config.networking.hostName;
      upnp = "disabled";
      address_family = "both";
      origin_web_ui_allowed = "wan";
      capture = "kms";
      encoder = "vaapi";
      key_rightalt_to_key_win = "enabled";
    };
    applications.apps = [
      {
        name = "Desktop";
      }
    ];
  };

  services.openssh = {
    enable = true;
    openFirewall = false;
    settings.PermitRootLogin = "no";
  };

  users.users.${user.name}.extraGroups = [ "uinput" ];

  networking.firewall.interfaces.${tailscaleInterface} = {
    allowedTCPPorts = [
      22
      47984
      47989
      47990
      48010
    ];
    allowedUDPPorts = [
      47998
      47999
      48000
      48002
      48010
    ];
  };

  systemd.sleep.settings.Sleep = {
    AllowSuspend = false;
    AllowHibernation = false;
    AllowHybridSleep = false;
    AllowSuspendThenHibernate = false;
  };

  home-manager.users.${user.name} = {
    systemd.user.services.remote-session-lock = {
      Unit = {
        Description = "Lock the automatic remote desktop session";
        After = [
          "graphical-session.target"
          "sunshine.service"
        ];
        Wants = [ "sunshine.service" ];
        PartOf = [ "graphical-session.target" ];
      };
      Service.ExecStart = lockRemoteSession;
      Install.WantedBy = [ "graphical-session.target" ];
    };
  };
}
