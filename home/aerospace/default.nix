# Tiling window manager (AeroSpace) and menu bar (SketchyBar).
#
# aerospace.toml is kept as TOML and read into Nix, so it stays easy to
# compare with AeroSpace's docs. The sketchybar shell scripts are linked
# as-is.
{ config, lib, pkgs, ... }:
{
  options.dotfiles.aerospace.enable = lib.mkEnableOption "AeroSpace and SketchyBar" // {
    default = pkgs.stdenv.hostPlatform.isDarwin;
  };

  config = lib.mkIf config.dotfiles.aerospace.enable {
    programs.aerospace = {
      enable = true;
      # home-manager starts AeroSpace at login with a launchd agent, which
      # overrides `start-at-login` in aerospace.toml.
      launchd.enable = true;
      settings = builtins.fromTOML (builtins.readFile ./aerospace.toml);
    };

    home.packages = with pkgs; [
      sketchybar # started by aerospace.toml's after-startup-command
      jankyborders # `borders`, same
    ];

    # sketchybar runs scripts from this directory; the execute bits from
    # git carry through to the Nix store.
    xdg.configFile."sketchybar".source = ./sketchybar;
  };
}
