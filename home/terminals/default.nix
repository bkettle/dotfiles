# Terminal emulators. On by default on macOS; headless Linux machines don't
# need them, so a Linux desktop turns them on in its host file.
{ lib, pkgs, ... }:
{
  imports = [
    ./ghostty.nix
    ./alacritty
  ];

  options.dotfiles.terminals.enable = lib.mkEnableOption "terminal emulators" // {
    default = pkgs.stdenv.hostPlatform.isDarwin;
  };
}
