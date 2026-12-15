# Alacritty, kept for machines where Ghostty isn't available.
# Themes are in ./themes; switch by changing `theme` below.
{ config, lib, ... }:
let
  theme = ./themes/night-owl.toml;
in
{
  programs.alacritty = {
    enable = config.dotfiles.terminals.enable;
    # Config only; install the app separately if you want it.
    package = null;

    settings = lib.recursiveUpdate (builtins.fromTOML (builtins.readFile theme)) {
      window = {
        decorations = "none";
        padding = {
          x = 5;
          y = 5;
        };
      };
      font.size = 14;
    };
  };
}
