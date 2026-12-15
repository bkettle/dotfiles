{ config, ... }:
{
  programs.tmux = {
    enable = true;
    prefix = "C-a";
    escapeTime = 0; # don't wait for escape sequences
    terminal = "screen-256color";
    mouse = true;
    keyMode = "vi";
    baseIndex = 1; # windows and panes, to match the keyboard
    historyLimit = 65536;
    sensibleOnTop = false;

    extraConfig = ''
      set -g status-bg blue
      set -g status-fg black

      # move between panes like vim
      bind h select-pane -L
      bind j select-pane -D
      bind k select-pane -U
      bind l select-pane -R

      bind -T copy-mode-vi "v" send -X begin-selection
      bind -T copy-mode-vi "V" send -X rectangle-toggle
      bind -T copy-mode-vi "y" send -X copy-selection-and-cancel

      # easy resizing of panes
      bind -r J resize-pane -D 5
      bind -r K resize-pane -U 5
      bind -r H resize-pane -L 5
      bind -r L resize-pane -R 5

      # create new windows/panes in same directory
      bind c new-window -c "#{pane_current_path}"
      bind "\"" split-window -c "#{pane_current_path}"
      bind % split-window -h -c "#{pane_current_path}"

      # renumber windows sequentially after closing any of them
      set -g renumber-windows on

      # clear history (for looking through output, etc)
      bind C-k clear-history \; display-message "history cleared"
      # clear screen and history with a single keypress
      bind C-b send-keys -R ^M \; clear-history \; display-message "history and screen cleared"

      bind C-r source-file ${config.xdg.configHome}/tmux/tmux.conf \; display-message "configuration reloaded"
    '';
  };
}
