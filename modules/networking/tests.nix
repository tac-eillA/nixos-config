{ lib }:

let
  evalExposures =
    { backend ? "iptables"
    , exposures
    }:
    lib.evalModules {
      modules = [
        ./exposure.nix
        {
          options.assertions = lib.mkOption {
            type = lib.types.listOf lib.types.unspecified;
            default = [ ];
          };

          options.networking.firewall = {
            backend = lib.mkOption {
              type = lib.types.enum [
                "iptables"
                "nftables"
              ];
              default = backend;
            };
            allowedTCPPorts = lib.mkOption {
              type = lib.types.listOf lib.types.port;
              default = [ ];
            };
            allowedUDPPorts = lib.mkOption {
              type = lib.types.listOf lib.types.port;
              default = [ ];
            };
            extraCommands = lib.mkOption {
              type = lib.types.lines;
              default = "";
            };
            extraInputRules = lib.mkOption {
              type = lib.types.lines;
              default = "";
            };
          };

          config.local.network.exposures = exposures;
        }
      ];
    };

  failedMessages =
    result:
    map
      (assertion: assertion.message)
      (lib.filter (assertion: !assertion.assertion) result.config.assertions);

  validExposures = [
    {
      name = "public-http";
      port = 80;
      protocols = [ "tcp" ];
      public = true;
    }
    {
      name = "public-https";
      port = 443;
      protocols = [
        "tcp"
        "udp"
      ];
      public = true;
      sources = [ ];
    }
    {
      name = "mixed";
      port = 443;
      protocols = [
        "tcp"
        "udp"
      ];
      sources = [
        "10.0.0.15/32"
        "fd00::/8"
      ];
    }
    {
      name = "lan-ssh";
      port = 22;
      protocols = [ "tcp" ];
      sources = [ "10.254.1.0/24" ];
      public = false;
    }
    {
      name = "tailnet-app";
      port = 3000;
      protocols = [
        "tcp"
        "udp"
      ];
      sources = [ "100.64.0.0/10" ];
    }
  ];

  expectedIptables = lib.concatStringsSep "\n" [
    "iptables -w -A nixos-fw -p tcp -s 10.0.0.15/32 --dport 443 -j nixos-fw-accept"
    "iptables -w -A nixos-fw -p udp -s 10.0.0.15/32 --dport 443 -j nixos-fw-accept"
    "ip6tables -w -A nixos-fw -p tcp -s fd00::/8 --dport 443 -j nixos-fw-accept"
    "ip6tables -w -A nixos-fw -p udp -s fd00::/8 --dport 443 -j nixos-fw-accept"
    "iptables -w -A nixos-fw -p tcp -s 10.254.1.0/24 --dport 22 -j nixos-fw-accept"
    "iptables -w -A nixos-fw -p tcp -s 100.64.0.0/10 --dport 3000 -j nixos-fw-accept"
    "iptables -w -A nixos-fw -p udp -s 100.64.0.0/10 --dport 3000 -j nixos-fw-accept"
  ] + "\n";

  expectedNftables = lib.concatStringsSep "\n" [
    "ip saddr { 10.0.0.15/32 } tcp dport { 443 } accept"
    "ip saddr { 10.0.0.15/32 } udp dport { 443 } accept"
    "ip6 saddr { fd00::/8 } tcp dport { 443 } accept"
    "ip6 saddr { fd00::/8 } udp dport { 443 } accept"
    "ip saddr { 10.254.1.0/24 } tcp dport { 22 } accept"
    "ip saddr { 100.64.0.0/10 } tcp dport { 3000 } accept"
    "ip saddr { 100.64.0.0/10 } udp dport { 3000 } accept"
  ] + "\n";

  iptablesResult = evalExposures {
    backend = "iptables";
    exposures = validExposures;
  };
  nftablesResult = evalExposures {
    backend = "nftables";
    exposures = validExposures;
  };
  iptablesConfig = iptablesResult.config.networking.firewall;
  nftablesConfig = nftablesResult.config.networking.firewall;

  invalid = overrides: failedMessages (evalExposures {
    exposures = [ ({ name = "test"; port = 80; protocols = [ "tcp" ]; } // overrides) ];
  });
  legacyInvalid = evalExposures {
    exposures = [
      { name = "duplicate"; port = 80; protocols = [ "tcp" ]; public = true; }
      { name = "duplicate"; port = 81; protocols = [ ]; public = true; }
      { name = "repeated-protocol"; port = 82; protocols = [ "tcp" "tcp" ]; public = true; }
    ];
  };
in
assert failedMessages iptablesResult == [ ];
assert failedMessages nftablesResult == [ ];
assert iptablesConfig.allowedTCPPorts == [
  80
  443
];
assert iptablesConfig.allowedUDPPorts == [ 443 ];
assert iptablesConfig.extraCommands == expectedIptables;
assert iptablesConfig.extraInputRules == "";
assert nftablesConfig.extraCommands == "";
assert nftablesConfig.extraInputRules == expectedNftables;
assert nftablesConfig.allowedTCPPorts == iptablesConfig.allowedTCPPorts;
assert nftablesConfig.allowedUDPPorts == iptablesConfig.allowedUDPPorts;
assert invalid { } == [ "Host exposures require sources unless public = true: test" ];
assert invalid { sources = [ ]; } == invalid { };
assert invalid { public = true; sources = [ "10.0.0.0/8" ]; }
  == [ "Host public exposures must not declare sources: test" ];
assert lib.elem "Host exposure names must be unique." (
  failedMessages legacyInvalid
);
assert lib.elem "Host exposures require at least one transport protocol: duplicate" (
  failedMessages legacyInvalid
);
assert lib.elem "Host exposures cannot repeat transport protocols: repeated-protocol" (
  failedMessages legacyInvalid
);
true
