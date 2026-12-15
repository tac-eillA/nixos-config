{ config, lib, ... }:

let
  cfg = config.local.roles.technitium-dns;
in
{
  options.local.roles.technitium-dns = {
    enable = lib.mkEnableOption "the Technitium DNS workload";
  };

  config = lib.mkIf cfg.enable {
    services.technitium-dns-server = {
      enable = true;
      openFirewall = false;
    };
  };
}
