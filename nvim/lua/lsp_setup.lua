-- Set up lspconfig.
local capabilities = vim.lsp.protocol.make_client_capabilities()
-- Replace <YOUR_LSP_SERVER> with each lsp server you've enabled.
local lspconfig = require'lspconfig'

lspconfig.gopls.setup {
  capabilities = capabilities
}
lspconfig.pyright.setup{}
lspconfig.eslint.setup{}
lspconfig.ruff_lsp.setup{}
lspconfig.ocamllsp.setup{}

