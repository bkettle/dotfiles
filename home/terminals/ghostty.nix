# https://ghostty.org/docs/config
{ config, lib, pkgs, ... }:
{
  programs.ghostty = {
    enable = config.dotfiles.terminals.enable;
    # nixpkgs' `ghostty` builds from source and is Linux-only; on macOS,
    # `ghostty-bin` repackages the official signed app.
    package = if pkgs.stdenv.hostPlatform.isDarwin then pkgs.ghostty-bin else pkgs.ghostty;

    settings = {
      macos-titlebar-style = "hidden";
      window-padding-x = 8;
      window-padding-y = 8;
    }
    // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
      # Nix handles updates; the app updating itself would fight with that.
      auto-update = "off";
    };
  };
}
