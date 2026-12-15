{ appimageTools, fetchurl, lib, opencode-desktop }:

let
  pins = lib.importJSON ./app-versions.json;
  release = pins.opencode-desktop;
  pname = "opencode-desktop";
  inherit (release) version;
  src = fetchurl release.sources.x86_64-linux;
  contents = appimageTools.extract { inherit pname version src; };
in
if lib.versionAtLeast opencode-desktop.version version then opencode-desktop
else appimageTools.wrapType2 {
  inherit pname version src;
  extraInstallCommands = ''
    mkdir -p "$out/share/applications"
    cp -r ${contents}/usr/share/icons "$out/share/"
    desktop="$out/share/applications/ai.opencode.desktop.desktop"
    cp ${contents}/ai.opencode.desktop.desktop "$desktop"
    substituteInPlace "$desktop" \
      --replace-fail 'Exec=AppRun --no-sandbox %U' 'Exec=${pname} %U'
  '';
  meta = {
    inherit (opencode-desktop.meta) description homepage license;
    mainProgram = pname;
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
