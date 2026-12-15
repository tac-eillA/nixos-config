{ ... }:

let
  palette = import ./palette.nix;
in
{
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

      set -g status-style "bg=#${palette.base},fg=#${palette.text}"
      set -g status-left "#[fg=#${palette.blue},bold] #S "
      set -g status-right "#[fg=#${palette.green}]%H:%M "
      set -g window-status-current-format "#[fg=#${palette.base},bg=#${palette.blue},bold] #I:#W "
      set -g window-status-format "#[fg=#${palette.overlay0}] #I:#W "
      set -g pane-border-style "fg=#${palette.surface1}"
      set -g pane-active-border-style "fg=#${palette.blue}"
    '';
  };
}
