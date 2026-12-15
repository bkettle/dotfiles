# dotfiles

Configuration for my computers, as a Nix flake. On macOS, [nix-darwin](https://github.com/nix-darwin/nix-darwin) manages the system and runs [home-manager](https://github.com/nix-community/home-manager) for my user. On Linux, home-manager runs on its own. Both use the same `home/` modules.

## Layout

```
flake.nix              inputs; a `default` config for any machine, plus named Macs
install.sh             sets up a Linux machine (and Coder dev boxes); on a Mac, runs nix-rebuild
hosts/<machine>.nix    optional: only what one machine does differently
darwin/                nix-darwin modules shared by every Mac
  default.nix          imports the rest; user, platform, login shell
  nix.nix              Nix settings and garbage collection
  fonts.nix
  preferences.nix      macOS preferences (key repeat)
  homebrew.nix         the few things nixpkgs doesn't have
home/                  home-manager modules, every OS
  default.nix          imports every module, common packages
  shell/               zsh + bash, aliases, prompt, keybindings, zoxide, fzf-git
  git.nix  tmux.nix  gpg.nix
  neovim/              plugins and LSP servers in default.nix; vim/lua config beside it
  terminals/           ghostty, alacritty (+ themes); on by default on macOS
  darktable/           off by default; linked to the checkout because darktable rewrites it
  aerospace/           on by default on macOS; aerospace + sketchybar
  i3/                  off by default
  nix-rebuild.nix      the `nix-rebuild` command
```

Each module keeps its Nix file next to any files that aren't worth translating to Nix (scripts, snippets, app-native config). Optional modules are switched with `dotfiles.<name>.enable` in a host file.

## Linux, and any machine with no setup

```sh
git clone https://github.com/bkettle/dotfiles ~/.dotfiles && ~/.dotfiles/install.sh
```

`install.sh` installs Nix (multi-user if the machine runs systemd and has passwordless sudo, otherwise single-user, which works in containers), applies the `default` configuration, and sets the login shell to the distro's zsh if there is one. Without passwordless sudo, it stops and prints the one command to run first. It's safe to re-run. On a Mac it only runs `nix-rebuild`; the first nix-darwin setup is below.

On a Coder dev box, set this repo as your dotfiles URL (account settings, or `coder dotfiles https://github.com/bkettle/dotfiles`). Coder clones it to `~/.config/coderv2/dotfiles` and runs `install.sh`, which links `~/.dotfiles` to that checkout.

`default` reads the platform, `$USER` and `$HOME` from the machine it runs on (that's what `--impure` allows), so nothing about the machine needs to be in this repo. To apply it by hand, e.g. on a Mac without nix-darwin:

```sh
nix --extra-experimental-features 'nix-command flakes' run 'home-manager/master' -- \
  switch --flake "$HOME/.dotfiles#default" --impure -b before-home-manager
```

## Long-lived Macs (nix-darwin)

nix-darwin also manages system settings, Homebrew, fonts and Nix garbage collection. Each Mac has a named entry under `darwinConfigurations` in `flake.nix` (`work-mac`, `personal-mac`), plus a host file if it differs from the defaults. Homebrew must be installed. Install Nix with the official installer, not Determinate: nix-darwin manages Nix itself.

```sh
# first time
sudo nix --extra-experimental-features 'nix-command flakes' \
  run 'nix-darwin/master#darwin-rebuild' -- switch --flake "$HOME/.dotfiles#work-mac"
```

## Applying changes

Every machine gets a `nix-rebuild` command that applies `~/.dotfiles` with the right configuration. Nothing changes until you run it. After editing:

```sh
git add -A        # Nix only sees files git knows about; new files must be added
nix-rebuild
```

Edits to files git already tracks are picked up without `git add` or committing; only new files need it. Extra arguments go to `darwin-rebuild` or `home-manager`, e.g. `nix-rebuild --show-trace`.

To update nixpkgs, home-manager and nix-darwin: `nix flake update --flake ~/.dotfiles`, then `nix-rebuild`.

Machine-specific settings that aren't version controlled go in `~/.zshrc_local`, `~/.bashrc_local` and `~/.gitconfig_local`.

## Adding a program

1. Find its name: `nix search nixpkgs <name>` or https://search.nixos.org/packages. Try it first with `nix shell 'nixpkgs#<name>'`.
2. Add it:
   - **Command-line tool, every machine:** `home.packages` in `home/default.nix`.
   - **Tool with config:** if home-manager has a `programs.<name>` module (https://home-manager-options.extranix.com), make `home/<name>.nix` with `programs.<name> = { enable = true; ... };` and add it to the imports in `home/default.nix`. `home/tmux.nix` is a small example.
   - **One machine only:** its host file, e.g. `home-manager.users.${user}.home.packages = [ pkgs.<name> ];` (add `pkgs` to the file's arguments).
   - **macOS only:** `lib.optionals pkgs.stdenv.hostPlatform.isDarwin [ pkgs.<name> ]`.
   - **Mac app not in nixpkgs:** `casks` in `darwin/homebrew.nix`.
3. `git add -A`, then `nix-rebuild`.

## Moving over from the old dotbot setup (work Mac)

Switching `~/.dotfiles` to this layout leaves dotbot's links pointing at files that no longer exist, and home-manager stops at the first broken link it needs to replace. Delete them before switching (this only removes broken links into `~/.dotfiles`):

```sh
find ~ -maxdepth 4 -type l -lname "$HOME/.dotfiles/*" ! -exec test -e {} \; -delete
```

Anything else in the way gets renamed to `*.before-home-manager`. nix-darwin will refuse to replace `/etc/zshrc` and `/etc/bashrc` until you rename them; it prints the command. Quote flake references in zsh (`"$HOME/.dotfiles#work-mac"`): with `extendedglob` on, `#` is a glob character.

After the first switch:

```sh
zoxide import --from=z ~/.z     # keep your z history
mv ~/.zhistory ~/.config/zsh/.zsh_history   # where home-manager keeps zsh history

# now installed by Nix
brew uninstall fzf neovim ripgrep tmux tree
brew uninstall --cask aerospace
rm -rf /Applications/Ghostty.app
```

Nix-installed apps are copied to `~/Applications/Home Manager Apps`. macOS will ask again for AeroSpace's accessibility permission and to allow its login item.
