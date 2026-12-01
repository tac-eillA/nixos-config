{
  description = "Scylla — NixOS workstations and Podman servers";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nix-flatpak.url = "github:gmodena/nix-flatpak";
    noctalia = {
      url = "github:noctalia-dev/noctalia";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{ nixpkgs, ... }:
    let
      system = "x86_64-linux";
      lib = nixpkgs.lib;

      mkHost =
        hostname:
        lib.nixosSystem {
          inherit system;
          specialArgs = {
            inherit inputs;
          };
          modules = [ ./hosts/${hostname}/configuration.nix ];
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
          description = "A Scylla workstation or server configuration";
        };
      };

      formatter.${system} = (import nixpkgs {
        inherit system;
      }).nixpkgs-fmt;
    };
}
