# Entry point for everything shared between machines. Each tool lives in its
# own module, next to any config files it needs that aren't worth translating
# into Nix (scripts, snippets, app-native config formats).
#
# Modules that only make sense on some machines are behind a
# `dotfiles.<name>.enable` switch that a host file in ../hosts turns on.
{ config, lib, pkgs, ... }:
{
  imports = [
    ./shell
    ./git.nix
    ./neovim
    ./tmux.nix
    ./terminals
    ./gpg.nix
    ./darktable
    ./aerospace
    ./i3
    ./nix-rebuild.nix
  ];

  options.dotfiles.path = lib.mkOption {
    type = lib.types.str;
    default = "${config.home.homeDirectory}/.dotfiles";
    description = ''
      Where this repo is checked out. Only needed for files that an app
      rewrites itself: those are linked to the checkout, not the read-only
      Nix store.
    '';
  };

  config = {
    programs.home-manager.enable = true;

    # The home-manager release this config was written against. It controls
    # defaults that changed between releases, not which version is installed.
    # Don't change it here: that would change defaults on every machine at
    # once. A machine that needs a different value sets it in its host file.
    home.stateVersion = lib.mkDefault "26.11";

    # Sets the XDG_* variables, and puts config in ~/.config where a program
    # supports both (AeroSpace, for one, otherwise uses ~/.aerospace.toml).
    xdg.enable = true;

    # Turn on flakes for every nix command. nix-darwin already does this
    # system-wide on Macs; on Linux nothing else would.
    xdg.configFile."nix/nix.conf".text = ''
      experimental-features = nix-command flakes
    '';

    # CLI tools with no config of their own.
    home.packages = with pkgs; [
      just
      ripgrep
      tree
      glow
    ];

    home.sessionPath = [
      "$HOME/.local/bin"
      "$HOME/bin"
    ];
  };
}
