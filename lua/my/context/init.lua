--- @class my.context
local M = {}

local contexts = {}

--- @param ns string
--- @param context any
function M.set(ns, context)
  contexts[ns] = context
end

--- @param ns string
--- @return any
function M.get(ns)
  return vim.deepcopy(contexts[ns])
end

return M
