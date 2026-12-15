# Fonts installed for every app on the Mac.
{ pkgs, ... }:
{
  fonts.packages = [
    pkgs.nerd-fonts.hack # used by the sketchybar config
  ];
}
