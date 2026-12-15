# macOS preferences (what `defaults write` sets). Applied on every switch;
# some only take effect after logging out and back in.
{ ... }:
{
  system.defaults.NSGlobalDomain = {
    # Fast key repeat. Units are 15ms: start repeating after 180ms, then
    # repeat every 30ms.
    InitialKeyRepeat = 12;
    KeyRepeat = 2;
    # Holding a key repeats it instead of showing the accent picker.
    ApplePressAndHoldEnabled = false;
  };
}
