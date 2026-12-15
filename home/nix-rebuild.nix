# `nix-rebuild`: applies this repo to the machine it runs on. flake.nix sets the
# command for each configuration, so every machine's `nix-rebuild` already knows
# whether it's a nix-darwin Mac or home-manager on its own, and its name.
# Extra arguments are passed through, e.g. `nix-rebuild --show-trace`.
{ config, lib, pkgs, ... }:
let
  cfg = config.dotfiles.rebuild;
in
{
  options.dotfiles.rebuild.command = lib.mkOption {
    type = lib.types.nullOr lib.types.str;
    default = null;
    description = "Command that applies this configuration; set in flake.nix.";
  };

  config = lib.mkIf (cfg.command != null) {
    home.packages = [
      (pkgs.writeShellScriptBin "nix-rebuild" ''
        # Make sure `nix` is findable even if this shell never loaded Nix's
        # setup script: multi-user installs keep it in the default profile.
        export PATH="$HOME/.nix-profile/bin:/nix/var/nix/profiles/default/bin:$PATH"
        exec ${cfg.command} "$@"
      '')
    ];
  };
}
