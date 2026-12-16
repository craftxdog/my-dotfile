local M = {}

function M.dump(...)
  local values = { ... }
  local value = #values == 1 and values[1] or values
  vim.notify(vim.inspect(value), vim.log.levels.INFO, { title = "Debug" })
end

return M
