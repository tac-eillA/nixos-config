{
  imports = [ ../../modules/profiles/dns.nix ];

  systemd.network.networks."10-uplink".address = [ "10.254.1.211/24" ];
}
