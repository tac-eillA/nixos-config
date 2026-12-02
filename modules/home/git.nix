{
  pkgs,
  ...
}:

let
  user = import ../../lib/user.nix;
in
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
      user = {
        name = user.git.name;
        email = user.git.email;
      };
    };
  };
}
