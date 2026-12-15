{ pkgs, ... }:

let
  updateApps = pkgs.writeShellApplication {
    name = "update-apps";
    runtimeInputs = with pkgs; [
      coreutils
      curl
      git
      gh
      jq
      nix
    ];
    text = builtins.readFile ../../scripts/update-apps;
  };
in
{
  home.packages = [ updateApps ];
}
