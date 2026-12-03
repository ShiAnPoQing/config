--- @class my.command
--- @field proxy my.command.proxy
local M = my.module.defer_require("my.command", {
  proxy = true,
})

--- @param name string
--- @param cmd string|fun(args: vim.api.keyset.create_user_command.command_args)
--- @param opts? vim.api.keyset.user_command
function M.create(name, cmd, opts)
  vim.api.nvim_create_user_command(name, cmd, opts or {})
end

function M.del() end

return M
