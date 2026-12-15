{
  # Use server.nix for a server and omit workstation user overrides.
  imports = [ ../../modules/profiles/workstation.nix ];

  # Override the shared identity here if needed.
  # local.user = {
  #   name = "username";
  #   fullName = "Full Name";
  #   git.name = "Full Name";
  #   git.email = "user@example.com";
  # };
}
