{ ... }:

{
  programs.zsh.enable = true;

  nix = {
    settings = {
      download-buffer-size = 200000000;
      auto-optimise-store = true;
      substituters = [
        "https://nix-community.cachix.org/"
      ];
      trusted-public-keys = [
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      ];
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      warn-dirty = false;
      keep-outputs = true;
      keep-derivations = true;
    };
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 20d";
    };
  };

  nixpkgs.config.allowUnfree = true;
  system.stateVersion = "26.11";
}
