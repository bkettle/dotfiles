# System-level config shared by every Mac. Per-user config lives in ../home
# and is applied by home-manager, which nix-darwin runs (see ../flake.nix).
{ lib, user, ... }:
{
  imports = [
    ./nix.nix
    ./fonts.nix
    ./preferences.nix
    ./homebrew.nix
  ];

  # Defaults for every Mac; a host file can override them.
  nixpkgs.hostPlatform = lib.mkDefault "aarch64-darwin";
  # The nix-darwin release these Macs were set up with. Don't bump it
  # without reading `darwin-rebuild changelog`.
  system.stateVersion = lib.mkDefault 7;

  system.primaryUser = user;
  users.users.${user}.home = "/Users/${user}";

  # Puts Nix on PATH in /etc/zshrc. Your own zsh config is in ../home/shell.
  programs.zsh.enable = true;
  # So zsh completion finds completions for packages home-manager installs.
  environment.pathsToLink = [ "/share/zsh" ];
}
