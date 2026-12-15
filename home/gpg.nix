# GnuPG. Keys and trust stay as they are in ~/.gnupg; home-manager only
# installs gpg and writes its config files.
{ config, lib, pkgs, ... }:
{
  programs.gpg.enable = true;

  # Touch ID for gpg passphrases. pinentry-touchid isn't in nixpkgs; it's
  # installed with Homebrew by ../darwin/homebrew.nix.
  home.file."${config.programs.gpg.homedir}/gpg-agent.conf" = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    text = ''
      pinentry-program /opt/homebrew/bin/pinentry-touchid
    '';
  };
}
