# zsh (main shell) and bash, plus the CLI helpers they load.
{ pkgs, ... }:
let
  aliases = import ./aliases.nix;
  functions = builtins.readFile ./functions.sh;
in
{
  home.packages = [
    pkgs.fzf
    pkgs.fzf-git-sh
  ];

  # Replaces rupa/z. It provides the same `z` command. To bring over your old
  # history, run once: zoxide import --from=z ~/.z
  programs.zoxide.enable = true;

  home.sessionVariables.LESS = "-r";

  programs.zsh = {
    enable = true;
    defaultKeymap = "emacs";
    autocd = true;
    shellAliases = aliases;

    setOptions = [
      "CORRECT" # auto correct mistakes
      "EXTENDED_GLOB" # regex-ish globbing with *
      "NO_CASE_GLOB" # case insensitive globbing
      "RC_EXPAND_PARAM" # array expansion with parameters
      "NO_CHECK_JOBS" # don't warn about running jobs on exit
      "NUMERIC_GLOB_SORT" # sort filenames numerically when it makes sense
      "NO_BEEP"
    ];

    # Runs after compinit, aliases and setOptions. Order inside matters:
    # `colors` has to be loaded before prompt.zsh expands $fg.
    initContent = ''
      autoload -U colors zcalc && colors

      zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'   # case insensitive completion
      zstyle ':completion:*' list-colors "''${(s.:.)LS_COLORS}"     # colored completion
      zstyle ':completion:*' rehash true                          # find new executables in PATH
      zstyle ':completion:*' accept-exact '*(N)'
      zstyle ':completion:*' use-cache on
      zstyle ':completion:*' cache-path "''${XDG_CACHE_HOME:-$HOME/.cache}/zsh"

      WORDCHARS=''${WORDCHARS//\/[&.;]}  # don't treat these as part of a word

      # colored man pages
      export LESS_TERMCAP_mb=$'\E[01;32m'
      export LESS_TERMCAP_md=$'\E[01;32m'
      export LESS_TERMCAP_me=$'\E[0m'
      export LESS_TERMCAP_se=$'\E[0m'
      export LESS_TERMCAP_so=$'\E[01;47;34m'
      export LESS_TERMCAP_ue=$'\E[0m'
      export LESS_TERMCAP_us=$'\E[01;36m'

      ${functions}
      ${builtins.readFile ./prompt.zsh}
      ${builtins.readFile ./bindings.zsh}

      source ${pkgs.fzf-git-sh}/share/fzf-git-sh/fzf-git.sh

      # machine-specific settings that aren't version controlled
      [[ -r ~/.zshrc_local ]] && source ~/.zshrc_local
    '';
  };

  programs.bash = {
    enable = true;
    shellAliases = aliases;
    initExtra = ''
      ${functions}

      [[ -r ~/.bashrc_local ]] && source ~/.bashrc_local
    '';
  };
}
