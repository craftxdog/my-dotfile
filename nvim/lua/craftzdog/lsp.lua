local M = {}

function M.toggle_inlay_hints()
  vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
end

function M.toggle_autoformat()
  require("lazyvim.util").format.toggle()
end

return M
