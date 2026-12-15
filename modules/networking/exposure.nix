{ config, lib, ... }:

let
  cfg = config.local.network.exposures;
  firewallPolicy = import ./firewall-policy.nix { inherit lib; };

  exposureType = lib.types.submodule (
    { ... }:
    {
      options = {
        name = lib.mkOption {
          type = lib.types.nonEmptyStr;
          description = "Unique name for this firewall exposure.";
        };

        port = lib.mkOption {
          type = lib.types.port;
          description = "Listener port governed by this exposure.";
        };

        public = lib.mkOption {
          type = lib.types.bool;
          default = false;
          description = ''
            Whether the exposure is reachable from any source. Public exposures
            must not declare sources.
          '';
        };

        protocols = lib.mkOption {
          type = lib.types.listOf (lib.types.enum [
            "tcp"
            "udp"
          ]);
          description = "Transport protocols governed by this exposure.";
        };

        sources = firewallPolicy.sourcesOption;
      };
    }
  );

  names = map (exposure: exposure.name) cfg;
  reject = message: predicate:
    let
      invalid = map (item: item.name) (lib.filter predicate cfg);
    in
    {
      assertion = invalid == [ ];
      message = message + ": " + lib.concatStringsSep ", " invalid;
    };

  policies = map
    (
      exposure:
      {
        inherit (exposure) public sources;
        tcpPorts = lib.optional
          (builtins.elem "tcp" exposure.protocols)
          exposure.port;
        udpPorts = lib.optional
          (builtins.elem "udp" exposure.protocols)
          exposure.port;
      }
    )
    cfg;
in
{
  options.local.network.exposures = lib.mkOption {
    type = lib.types.listOf exposureType;
    default = [ ];
    description = ''
      Host firewall rules declared by the host configuration. Set public = true
      to open ports to all sources; otherwise sources must be non-empty. Service
      roles own listener configuration.
    '';
  };

  config = lib.mkMerge [
    {
      assertions = [
        {
          assertion = lib.length names == lib.length (lib.unique names);
          message = "Host exposure names must be unique.";
        }
        (reject "Host exposures require at least one transport protocol"
          (item: item.protocols == [ ]))
        (reject "Host exposures cannot repeat transport protocols"
          (item: item.protocols != lib.unique item.protocols))
        (reject "Host exposures require sources unless public = true"
          (item: !item.public && item.sources == [ ]))
        (reject "Host public exposures must not declare sources"
          (item: item.public && item.sources != [ ]))
      ];
    }
    (firewallPolicy.mkFirewallPolicies {
      backend = config.networking.firewall.backend;
      inherit policies;
    })
  ];
}
