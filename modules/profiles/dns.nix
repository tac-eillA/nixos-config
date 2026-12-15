{ config, ... }:

{
  imports = [
    ./server.nix
  ];

  local.roles.technitium-dns.enable = true;

  local.network.exposures = [
    {
      name = config.networking.hostName;
      port = 53;
      protocols = [
        "tcp"
        "udp"
      ];
      sources = [ "10.254.1.0/24" ];
    }
    {
      name = "${config.networking.hostName}-dashboard";
      port = 5380;
      protocols = [ "tcp" ];
      sources = [ "100.64.0.0/10" ];
    }
  ];
}
