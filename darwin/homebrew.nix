# Homebrew, for the few things nixpkgs doesn't have. nix-darwin runs
# `brew bundle` on each switch. Homebrew itself must already be installed.
{ ... }:
{
  homebrew = {
    enable = true;
    # Leaves anything you installed by hand alone. Set to "uninstall" to make
    # this list the only things Homebrew has.
    onActivation.cleanup = "none";

    # Put Homebrew on PATH (`brew shellenv`) in every shell. Nix's own
    # programs are installed separately, so Homebrew only needs to be there
    # for `brew` and what's listed below.
    enableZshIntegration = true;
    enableBashIntegration = true;

    taps = [ "jorgelbg/tap" ];
    brews = [
      "pinentry-touchid" # used by ../home/gpg.nix
    ];
  };
}
