# i3 window manager, for Linux desktops. Off unless a host turns it on.
{ config, lib, ... }:
{
  options.dotfiles.i3.enable = lib.mkEnableOption "i3 config";

  config = lib.mkIf config.dotfiles.i3.enable {
    xdg.configFile."i3/config".source = ./i3.conf;
  };
}
