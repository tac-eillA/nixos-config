{
  description = "NixOS workstations and servers";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nix-stable.url = "github:NixOS/nixpkgs/nixos-26.05";
    nixos-hardware = {
      url = "github:nixos/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-flatpak.url = "github:gmodena/nix-flatpak";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{ nixpkgs, ... }:
    let
      system = "x86_64-linux";
      lib = nixpkgs.lib;
      pkgs = nixpkgs.legacyPackages.${system};

      pkgsStable = import inputs.nix-stable {
        inherit system;
        config.allowUnfree = true;
      };

      mkHost = hostname: lib.nixosSystem {
        inherit system;
        specialArgs = { inherit inputs pkgsStable; };
        modules = [
          { networking.hostName = hostname; }
          ./hosts/${hostname}/hardware-configuration.nix
          ./hosts/${hostname}/configuration.nix
        ];
      };

      hostDirectories = builtins.readDir ./hosts;
      hostNames = lib.filter
        (
          hostname:
          hostDirectories.${hostname} == "directory"
          && builtins.pathExists (./hosts + "/${hostname}/configuration.nix")
        )
        (builtins.attrNames hostDirectories);
    in
    {
      nixosConfigurations = lib.genAttrs hostNames mkHost;

      templates = rec {
        default = host;
        host = {
          path = ./templates/host;
          description = "A share-safe NixOS host configuration";
        };
      };

      checks.${system}.firewall =
        assert import ./modules/networking/tests.nix { inherit lib; };
        pkgs.runCommand "firewall-policy-tests" { } "touch $out";

      formatter.${system} = pkgs.nixpkgs-fmt;
    };
}
