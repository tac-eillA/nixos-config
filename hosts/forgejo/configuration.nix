{ config, ... }:

{
  imports = [ ../../modules/profiles/server.nix ];

  systemd.network.networks."10-uplink".address = [ "10.254.1.213/24" ];

  local.roles.forgejo = {
    enable = true;
    domain = "git.allie.sh";
    oidcDiscoveryUrl =
      "https://auth.allie.sh/application/o/forgejo/.well-known/openid-configuration";
    installAdminPackages = true;
  };

  local.network.exposures = [
    {
      name = "forgejo";
      port = config.local.roles.forgejo.port;
      protocols = [ "tcp" ];
      sources = [ "100.64.0.0/10" ];
    }
  ];
}
