{ stdenv, fetchurl, autoPatchelfHook, unzip, python3, makeWrapper }:

let
  python = python3.withPackages (p: [ p.huggingface-hub ]);
in
stdenv.mkDerivation {
  pname = "hrx-loom";
  version = "0.3.0";
  src = fetchurl {
    url = "https://files.pythonhosted.org/packages/9b/c1/86a4c6bb87d11966dc53990c1063c4dde1e7f3c5cf3efb9e03d5c75c3cc5/hrx_loom-0.3.0-py3-none-manylinux_2_39_x86_64.whl";
    hash = "sha256-YlK7DfJiNRF1vbLEqsoi/6Y9gNeRZZqk0vpckqCvQm8=";
  };
  nativeBuildInputs = [ autoPatchelfHook unzip makeWrapper ];
  buildInputs = [ stdenv.cc.cc.lib ];
  dontUnpack = true;
  installPhase = ''
    unzip -q "$src"
    mkdir -p $out/bin $out/lib
    cp -r loom $out/lib/
    cp hrx_loom-*.data/scripts/{loom-serve,loom-serve-sandbox,amdf-info,libiree.so,libloomc.so} $out/bin/
    chmod +x $out/bin/*
    makeWrapper ${python}/bin/python $out/bin/loom-fetch \
      --prefix PYTHONPATH : $out/lib \
      --add-flags "-c 'from loom.model.fetch_main import main; raise SystemExit(main())'"
  '';
  meta.platforms = [ "x86_64-linux" ];
}
