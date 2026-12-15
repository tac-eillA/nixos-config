{ config, ... }:

{
  imports = [ ../../modules/profiles/server.nix ];

  systemd.network.networks."10-uplink".address = [ "10.254.1.216/24" ];

  local.roles.vaultwarden = {
    enable = true;
    domain = "vault.allie.sh";
    oidcIssuer = "https://auth.allie.sh/application/o/vaultwarden/";
  };

  local.network.exposures = [
    {
      name = "vaultwarden";
      port = config.local.roles.vaultwarden.port;
      protocols = [ "tcp" ];
      sources = [ "100.64.0.0/10" ];
    }
  ];
}
