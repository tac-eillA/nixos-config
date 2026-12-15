{ chatgpt, fetchurl, lib }:

let
  release = (lib.importJSON ./app-versions.json).chatgpt;
  inherit (release) version;
in
# Keep nixpkgs' NixOS launcher and use the Codex binary shipped with this app.
if lib.versionAtLeast chatgpt.version version then chatgpt
else (chatgpt.override {
  codex = null;
  # The workstation enables nix-ld. Let this release manage its matching
  # runtime since the older nixpkgs runtime patches target a different bundle.
  skip-primary-runtime = true;
}).overrideAttrs {
  inherit version;
  src = fetchurl release.sources.x86_64-linux;
}
