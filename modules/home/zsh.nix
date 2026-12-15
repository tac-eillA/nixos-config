{ ... }:

let
  palette = import ./palette.nix;
in
{
  programs.zsh = {
    enable = true;
    autosuggestion = {
      enable = true;
      highlight = "fg=#${palette.overlay0}";
    };
    syntaxHighlighting = {
      enable = true;
      styles = {
        default = "fg=#${palette.text}";
        unknown-token = "fg=#${palette.red},bold";
        reserved-word = "fg=#${palette.mauve}";
        alias = "fg=#${palette.blue}";
        builtin = "fg=#${palette.blue}";
        function = "fg=#${palette.blue}";
        command = "fg=#${palette.blue}";
        precommand = "fg=#${palette.teal}";
        path = "fg=#${palette.green},underline";
        path_pathseparator = "fg=#${palette.surface0}";
        globbing = "fg=#${palette.yellow}";
        history-expansion = "fg=#${palette.yellow}";
        single-hyphen-option = "fg=#${palette.peach}";
        double-hyphen-option = "fg=#${palette.peach}";
        single-quoted-argument = "fg=#${palette.green}";
        double-quoted-argument = "fg=#${palette.green}";
        dollar-quoted-argument = "fg=#${palette.green}";
        dollar-double-quoted-argument = "fg=#${palette.pink}";
        back-double-quoted-argument = "fg=#${palette.pink}";
        back-quoted-argument = "fg=#${palette.pink}";
        assign = "fg=#${palette.pink}";
        redirection = "fg=#${palette.pink}";
        comment = "fg=#${palette.overlay1}";
      };
    };
    shellAliases = {
      ll = "ls -lah";
      la = "ls -A";
      l = "ls -CF";
      gs = "git status";
      ga = "git add";
      gc = "git commit";
      gp = "git push";
      gl = "git pull";
      nixc = "cd ~/nixos-config";
      rebuild = "sudo nixos-rebuild switch --flake ~/nixos-config#$(hostname)";
      rebuild-boot = "sudo nixos-rebuild boot --flake ~/nixos-config#$(hostname)";
      update = "nix flake update --flake ~/nixos-config";
      garbage = "sudo nix-collect-garbage --delete-older-than 20d";
      c = "clear";
    };
    initContent = ''
      bindkey -e
      PS1="%F{#${palette.blue}}%n@%m%f:%F{#${palette.green}}%~%f %F{#${palette.pink}}%#%f "
    '';
  };
}
