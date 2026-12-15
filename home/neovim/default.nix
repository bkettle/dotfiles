# Neovim with plugins and language servers from nixpkgs.
#
# Config is split by language:
#   init.vim       vimscript options, loaded first
#   lua/config/    lua config, loaded by `require('config')` after init.vim
#   after/         ftplugin overrides, linked into ~/.config/nvim/after
#   UltiSnips/     snippets, linked into ~/.config/nvim/UltiSnips
{ pkgs, ... }:
{
  programs.neovim = {
    enable = true;
    defaultEditor = true; # sets $EDITOR

    plugins = with pkgs.vimPlugins; [
      # navigation / search
      ack-vim
      fzf-vim
      nvim-tree-lua
      vim-easymotion
      vim-sneak
      incsearch-vim
      vista-vim

      # language support
      nvim-lspconfig
      vim-lsp-cxx-highlight
      vimtex

      # looks
      lightline-vim
      catppuccin-nvim
    ];

    # Language servers enabled in lua/config/lsp.lua. These are only on
    # neovim's PATH, not your shell's.
    extraPackages = with pkgs; [
      gopls
      pyright
      ruff
      vscode-langservers-extracted # eslint
    ];

    extraConfig = builtins.readFile ./init.vim;
    initLua = "require('config')";
  };

  # home-manager writes ~/.config/nvim/init.lua itself, so link the other
  # directories one by one instead of the whole ~/.config/nvim.
  xdg.configFile = {
    "nvim/lua".source = ./lua;
    "nvim/after".source = ./after;
    "nvim/UltiSnips".source = ./UltiSnips;
  };
}
