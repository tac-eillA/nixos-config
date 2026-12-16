{ lib, osConfig, ... }:

{
  programs.gh = {
    enable = true;
    settings.git_protocol = "https";
  };

  programs.git = {
    enable = true;
    package = null; # NixOS provides gitFull system-wide.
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
