#!/usr/bin/env bash
# Set up this repo on a Linux machine: install Nix if needed (multi-user
# when it can, single-user otherwise), then apply the
# `default` home-manager configuration. Safe to re-run. On a Mac that's
# already set up with nix-darwin, it runs nix-rebuild.
#
# Coder runs this automatically when the repo is your dotfiles URL
# (`coder dotfiles <url>`, or the Dotfiles setting on your account). It also
# works by hand: ./install.sh
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# Coder may not set USER; the `default` config reads it.
export USER="${USER:-$(id -un)}"
user="$USER"
export NIX_CONFIG="experimental-features = nix-command flakes"

log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33mwarning:\033[0m %s\n' "$*" >&2; }
die() { printf '\033[1;31merror:\033[0m %s\n' "$*" >&2; exit 1; }

[ "$(id -u)" -ne 0 ] || die "run this as your user, not root."

# Macs are managed by nix-darwin. Once a Mac has been set up (see the
# README), re-apply its configuration; this script doesn't do the first
# nix-darwin install.
if [ "$(uname -s)" = Darwin ]; then
  for cmd in "$(command -v nix-rebuild || true)" "/etc/profiles/per-user/$USER/bin/nix-rebuild"; do
    if [ -n "$cmd" ] && [ -x "$cmd" ]; then
      log "running nix-rebuild"
      exec "$cmd" ${1+"$@"}
    fi
  done
  die "nix-rebuild isn't installed yet. Set this Mac up with nix-darwin first; see the README."
fi
[ "$(uname -s)" = Linux ] || die "install.sh supports Linux and macOS only."

# nix-rebuild expects the repo at ~/.dotfiles. Coder clones it to
# ~/.config/coderv2/dotfiles, so link it.
if [ "$repo" != "$HOME/.dotfiles" ]; then
  if [ -L "$HOME/.dotfiles" ] || [ ! -e "$HOME/.dotfiles" ]; then
    ln -sfn "$repo" "$HOME/.dotfiles"
    log "linked ~/.dotfiles -> $repo"
  else
    warn "$HOME/.dotfiles already exists and isn't this checkout; nix-rebuild will use it."
  fi
fi

# Pick up an existing Nix install that isn't on PATH yet (e.g. in a
# non-login shell).
load_nix() {
  local f
  for f in "$HOME/.nix-profile/etc/profile.d/nix.sh" \
           /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh; do
    # shellcheck disable=SC1090
    if [ -e "$f" ]; then . "$f"; fi
  done
}
command -v nix >/dev/null || load_nix

if ! command -v nix >/dev/null; then
  command -v curl >/dev/null || die "curl is required to install Nix."
  command -v xz >/dev/null || die "xz is required to install Nix (e.g. apt install xz-utils)."
  can_sudo=0
  if sudo -n true 2>/dev/null; then can_sudo=1; fi

  if [ "$can_sudo" = 1 ] && [ -d /run/systemd/system ]; then
    # Multi-user (the recommended install): a systemd service does builds
    # as separate build users. --yes because there may be no terminal.
    log "installing Nix (multi-user)"
    sh <(curl -fsSL https://nixos.org/nix/install) --daemon --yes --no-channel-add
  else
    # Single-user: no daemon, so it works in containers without systemd.
    # The installer creates /nix with sudo; do it up front so it can't stop
    # at a password prompt with no terminal attached.
    log "installing Nix (single-user: no systemd or passwordless sudo)"
    if [ ! -e /nix ]; then
      [ "$can_sudo" = 1 ] ||
        die "/nix doesn't exist and sudo needs a password. Run: sudo install -d -m 0755 -o $user /nix"
      sudo install -d -m 0755 -o "$user" /nix
    fi
    # --no-modify-profile: home-manager writes the shell files, including the
    # line that puts Nix on PATH.
    sh <(curl -fsSL https://nixos.org/nix/install) --no-daemon --yes --no-channel-add --no-modify-profile
  fi

  load_nix
  command -v nix >/dev/null || die "Nix installed, but 'nix' still isn't on PATH."
fi

# Apply the config, using the home-manager version pinned in flake.lock.
# -b renames files that are in the way (e.g. the distro's ~/.bashrc).
log "applying home-manager configuration"
nix run --inputs-from "$repo" home-manager -- \
  switch --flake "$repo#default" --impure -b before-home-manager

# zsh is the main shell. Only switch to a zsh outside the Nix store: if /nix
# were wiped (e.g. a rebuilt dev box) a login shell pointing into it would
# lock you out.
if [ "$(basename "${SHELL:-}")" != zsh ]; then
  zsh_path="$(PATH=/usr/bin:/bin command -v zsh || true)"
  if [ -n "$zsh_path" ] && sudo -n true 2>/dev/null; then
    sudo chsh -s "$zsh_path" "$user" && log "login shell set to $zsh_path"
  else
    warn "login shell is still ${SHELL:-unknown}. Install zsh from your distro, then: chsh -s /usr/bin/zsh"
  fi
fi

log "done. Open a new shell; apply future changes with nix-rebuild."
