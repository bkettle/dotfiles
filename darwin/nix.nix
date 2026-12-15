# Settings for Nix itself, which nix-darwin manages on Macs.
{ ... }:
{
  nix = {
    settings.experimental-features = [
      "nix-command"
      "flakes"
    ];
    # Delete old generations weekly, and hard-link identical files in the store.
    gc = {
      automatic = true;
      options = "--delete-older-than 30d";
    };
    optimise.automatic = true;
  };
}
