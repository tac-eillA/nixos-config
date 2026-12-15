{ lib, osConfig, pkgs, ... }:

{
  programs.gh = {
    enable = true;
    settings.git_protocol = "https";
  };

  programs.git = {
    enable = true;
    package = pkgs.gitFull;
    lfs.enable = true;
    settings = {
      init.defaultBranch = "main";
      user =
        lib.optionalAttrs (osConfig.local.user.git.name != null)
          {
            name = osConfig.local.user.git.name;
          }
        // lib.optionalAttrs (osConfig.local.user.git.email != null) {
          email = osConfig.local.user.git.email;
        };
    };
  };
}
