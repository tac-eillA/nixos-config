{
  pkgs,
  ...
}:

let
  theme = import ../../lib/theme.nix;
  p = theme.palette;
in
{
  programs.zsh = {
    enable = true;
    autosuggestion = {
      enable = true;
      highlight = "fg=#${p.overlay0}";
    };
    syntaxHighlighting = {
      enable = true;
      styles = {
        default = "fg=#${p.text}";
        unknown-token = "fg=#${p.red},bold";
        reserved-word = "fg=#${p.mauve}";
        alias = "fg=#${p.blue}";
        builtin = "fg=#${p.blue}";
        function = "fg=#${p.blue}";
        command = "fg=#${p.blue}";
        precommand = "fg=#${p.teal}";
        path = "fg=#${p.green},underline";
        path_pathseparator = "fg=#${p.surface0}";
        globbing = "fg=#${p.yellow}";
        history-expansion = "fg=#${p.yellow}";
        single-hyphen-option = "fg=#${p.peach}";
        double-hyphen-option = "fg=#${p.peach}";
        single-quoted-argument = "fg=#${p.green}";
        double-quoted-argument = "fg=#${p.green}";
        dollar-quoted-argument = "fg=#${p.green}";
        dollar-double-quoted-argument = "fg=#${p.pink}";
        back-double-quoted-argument = "fg=#${p.pink}";
        back-quoted-argument = "fg=#${p.pink}";
        assign = "fg=#${p.pink}";
        redirection = "fg=#${p.pink}";
        comment = "fg=#${p.overlay1}";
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
      garbage = "sudo nix-collect-garbage -d";
      c = "clear";
    };
    initContent = ''
      bindkey -e
      autoload -Uz colors && colors
      PS1="%F{#${p.blue}}%n@%m%f:%F{#${p.green}}%~%f %F{#${p.pink}}%#%f "
    '';
  };

  xdg.configFile."ghostty/config.ghostty".text = ''
    # Catppuccin Mocha OLED
    background = #${p.base}
    foreground = #${p.text}
    cursor-color = #${p.rosewater}
    cursor-text = #${p.base}
    selection-background = #${p.surface0}
    selection-foreground = #${p.text}

    palette = 0=#${p.base}
    palette = 1=#${p.red}
    palette = 2=#${p.green}
    palette = 3=#${p.yellow}
    palette = 4=#${p.blue}
    palette = 5=#${p.pink}
    palette = 6=#${p.teal}
    palette = 7=#${p.subtext0}
    palette = 8=#${p.overlay0}
    palette = 9=#${p.red}
    palette = 10=#${p.green}
    palette = 11=#${p.yellow}
    palette = 12=#${p.blue}
    palette = 13=#${p.pink}
    palette = 14=#${p.teal}
    palette = 15=#${p.text}

    window-padding-x = 10
    window-padding-y = 8
    window-padding-balance = true
    window-decoration = none
    background-opacity = 1
  '';

  programs.tmux = {
    enable = true;
    baseIndex = 1;
    escapeTime = 10;
    keyMode = "vi";
    mouse = true;
    terminal = "tmux-256color";

    extraConfig = ''
      set -g renumber-windows on
      set -as terminal-overrides ",xterm-256color:RGB,tmux-256color:RGB"

      bind r source-file ~/.config/tmux/tmux.conf \; display-message "tmux config reloaded"
      bind | split-window -h
      bind - split-window -v

      set -g status-style "bg=#${p.base},fg=#${p.text}"
      set -g status-left "#[fg=#${p.blue},bold] #S "
      set -g status-right "#[fg=#${p.green}]%H:%M "
      set -g window-status-current-format "#[fg=#${p.base},bg=#${p.blue},bold] #I:#W "
      set -g window-status-format "#[fg=#${p.overlay0}] #I:#W "
      set -g pane-border-style "fg=#${p.surface1}"
      set -g pane-active-border-style "fg=#${p.blue}"
    '';
  };
}
