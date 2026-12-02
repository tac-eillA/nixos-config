{
  pkgs,
  ...
}:

{
  imports = [ ./development.nix ];

  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      stdenv.cc.cc
      zlib
      zstd
      openssl
      curl

      libX11
      libXcursor
      libXi
      libXinerama
      libXrandr
      libXxf86vm
      libxcb

      libxkbcommon
      wayland
      alsa-lib
      vulkan-loader
    ];
  };

  security.rtkit.enable = true;

  environment.systemPackages = with pkgs; [
    fzf
    fd
    ripgrep
    unzip
    p7zip
    file
    ghostty
    nixd

    pciutils
    usbutils
    btop

    vulkan-tools
    mesa-demos
    pavucontrol
    mangohud
    steam-run

    zed-editor-fhs
    claude-code
    codex
    opencode
    opencode-desktop
    python3
    rustc
    cargo
    rustfmt
    clippy
    rust-analyzer
    gcc
    clang-tools
    detect-secrets
  ];

  xdg.terminal-exec = {
    enable = true;
    settings.default = [ "com.mitchellh.ghostty.desktop" ];
  };

  # Run AppImage bundles directly instead of requiring manual extraction.
  boot.binfmt.registrations.appimage = {
    wrapInterpreterInShell = false;
    interpreter = "${pkgs.appimage-run}/bin/appimage-run";
    recognitionType = "magic";
    offset = 0;
    mask = ''\xff\xff\xff\xff\x00\x00\x00\x00\xff\xff\xff'';
    magicOrExtension = ''\x7fELF....AI\x02'';
  };
}
