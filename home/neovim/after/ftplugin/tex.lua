-- nvim-cmp isn't installed at the moment; skip rather than error on every .tex file
local ok, cmp = pcall(require, 'cmp')
if not ok then
  return
end

cmp.setup.buffer {
  formatting = {
    format = function(entry, vim_item)
        vim_item.menu = ({
          omni = (vim.inspect(vim_item.menu):gsub('%"', "")),
          buffer = "[Buffer]",
          -- formatting for other sources
          })[entry.source.name]
        return vim_item
      end,
  },
  sources = {
    { name = 'omni' },
    { name = 'buffer' },
    -- other sources
  },
}
