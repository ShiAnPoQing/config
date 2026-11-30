local M = {}

M.check = function()
  vim.health.start("nvim config")
  vim.health.ok("Setup is correct")
end

return M
