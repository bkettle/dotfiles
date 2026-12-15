# darktable rewrites darktablerc whenever you change a setting in the app, so
# these files link to the git checkout, not the read-only Nix store. That also
# means changes darktable makes show up in `git diff`.
{ config, lib, ... }:
let
  # Has to spell out this module's path in the repo: a Nix path like ./config
  # would point into the read-only store copy. Update it if this folder moves.
  link = file: config.lib.file.mkOutOfStoreSymlink "${config.dotfiles.path}/home/darktable/config/${file}";
in
{
  options.dotfiles.darktable.enable = lib.mkEnableOption "darktable config";

  config = lib.mkIf config.dotfiles.darktable.enable {
    xdg.configFile = {
      "darktable/darktablerc".source = link "darktablerc";
      "darktable/keyboardrc".source = link "keyboardrc";
      "darktable/lua/user/website-export.lua".source = link "lua/user/website-export.lua";
    };
  };
}
