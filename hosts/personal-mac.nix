# Personal laptop. Only what differs from the defaults in ../darwin and ../home.
#
# A Mac host file is a nix-darwin module: system settings at the top level,
# home-manager settings under `home-manager.users.${user}`.
{ user, ... }:
{
  home-manager.users.${user} = {
    dotfiles.darktable.enable = true;
  };
}
