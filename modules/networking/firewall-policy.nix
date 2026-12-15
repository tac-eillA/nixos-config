{ lib }:

let
  sourceType = lib.types.strMatching "[0-9A-Fa-f:.]+(/[0-9]{1,3})?";

  policyRules =
    policy:
    let
      ipv4Sources = lib.filter
        (source: !(lib.hasInfix ":" source))
        policy.sources;
      ipv6Sources = lib.filter
        (source: lib.hasInfix ":" source)
        policy.sources;

      addressFamilies = [
        {
          addressFamily = "ip";
          command = "iptables";
          sources = ipv4Sources;
        }
        {
          addressFamily = "ip6";
          command = "ip6tables";
          sources = ipv6Sources;
        }
      ];

      transports = [
        {
          protocol = "tcp";
          ports = policy.tcpPorts;
        }
        {
          protocol = "udp";
          ports = policy.udpPorts;
        }
      ];
    in
    lib.concatMap
      (family: map (transport: family // transport) transports)
      addressFamilies;

  renderIptablesRules =
    { command
    , ports
    , protocol
    , sources
    , ...
    }:
    lib.concatMapStrings
      (
        source:
        lib.concatMapStrings
          (
            port: ''
              ${command} -w -A nixos-fw -p ${protocol} -s ${lib.escapeShellArg source} --dport ${toString port} -j nixos-fw-accept
            ''
          )
          ports
      )
      sources;

  renderNftablesRules =
    { addressFamily
    , ports
    , protocol
    , sources
    , ...
    }:
    lib.optionalString (sources != [ ] && ports != [ ]) ''
      ${addressFamily} saddr { ${lib.concatStringsSep ", " sources} } ${protocol} dport { ${lib.concatMapStringsSep ", " toString ports} } accept
    '';

  renderPolicy =
    render:
    policy:
    lib.concatMapStrings render (policyRules policy);
in
{
  sourcesOption = lib.mkOption {
    type = lib.types.listOf sourceType;
    default = [ ];
    example = [
      "10.254.1.215/32"
      "fd00::/8"
    ];
    description = ''
      Source addresses or CIDR networks allowed through the firewall. Required
      for non-public exposures; must be empty when public is true.
    '';
  };

  mkFirewallPolicies =
    { backend
    , policies
    ,
    }:
    let
      publicPolicies = lib.filter (policy: policy.public) policies;
      restrictedPolicies = lib.filter (policy: !policy.public) policies;
      renderIptablesPolicy = renderPolicy renderIptablesRules;
      renderNftablesPolicy = renderPolicy renderNftablesRules;
    in
    {
      networking.firewall = {
        allowedTCPPorts = lib.unique (
          lib.concatMap (policy: policy.tcpPorts) publicPolicies
        );
        allowedUDPPorts = lib.unique (
          lib.concatMap (policy: policy.udpPorts) publicPolicies
        );

        extraCommands = lib.mkIf (backend == "iptables") (
          lib.concatMapStrings renderIptablesPolicy restrictedPolicies
        );

        extraInputRules = lib.mkIf (backend == "nftables") (
          lib.concatMapStrings renderNftablesPolicy restrictedPolicies
        );
      };
    };
}
