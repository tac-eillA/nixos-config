{ config, ... }:

{
  imports = [ ../../modules/profiles/server.nix ];

  systemd.network.networks."10-uplink".address = [ "10.254.1.210/24" ];

  local.roles.authentik = {
    enable = true;
    domain = "auth.allie.sh";
    installAdminPackages = true;
  };

  local.network.exposures = [
    {
      name = "authentik";
      port = config.local.roles.authentik.port;
      protocols = [ "tcp" ];
      sources = [ "100.64.0.0/10" ];
    }
  ];
}
