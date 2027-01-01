--- @class my.win.cursor.motion._context
local M = {}

local context

function M.set(ctx)
  context = ctx
end

function M.get()
  return vim.deepcopy(context)
end

return M
