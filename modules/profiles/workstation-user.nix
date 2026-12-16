{ config, lib, pkgs, ... }:

let
  cfg = config.local.user;
in
{
  options.local.user = {
    name = lib.mkOption {
      type = lib.types.str;
      default = "allison";
      description = "Primary local user managed by this configuration.";
    };

    fullName = lib.mkOption {
      type = lib.types.str;
      default = "Allison Snodgrass";
      description = "Display name for the primary local user.";
    };

    homeDirectory = lib.mkOption {
      type = lib.types.str;
      default = "/home/${cfg.name}";
      description = "Primary user's home directory.";
    };

    git = {
      name = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = "Allison Snodgrass";
        description = "Git author name; null leaves it unset.";
      };

      email = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = "email@allie.is";
        description = "Git author email; null leaves it unset.";
      };
    };
  };

  config = {
    users.users.${cfg.name} = {
      isNormalUser = true;
      description = cfg.fullName;
      home = cfg.homeDirectory;
      extraGroups = [ "wheel" "networkmanager" ]
        ++ lib.optional config.services.nordvpn.enable config.services.nordvpn.group;
      shell = pkgs.zsh;
    };

    home-manager.users.${cfg.name} = import ../home;
  };
}
