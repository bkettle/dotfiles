-- Server binaries come from programs.neovim.extraPackages in ../../default.nix;
-- nvim-lspconfig only supplies the per-server defaults.
vim.lsp.config('*', {
  capabilities = vim.lsp.protocol.make_client_capabilities(),
})

vim.lsp.enable({
  'gopls',
  'pyright',
  'eslint',
  'ruff',
  'ocamllsp', -- from opam, not Nix
})
