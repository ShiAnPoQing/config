--- @class (private) my.var
local M = {}

local var_specs = {
  in_global_cmd = {
    type = "boolean",
    default = false,
  },
  mode = {
    type = { "string", "nil" },
    default = nil,
  },
  ioperator = {
    type = "string",
    default = "",
  },
}

local vars = {}

--- @param k any
--- @param v any
function M.set(k, v, readonly)
  if not var_specs[k] then
    if readonly then
      vim.notify(string.format("my.v.%s: no such predefined var", k), vim.log.levels.ERROR)
    else
      vim.notify(string.format('my.var.set: no such predefined var "%s"', k), vim.log.levels.ERROR)
    end
    return false
  end
  if readonly then
    vim.notify(string.format("my.v.%s is readonly", k), vim.log.levels.ERROR)
    return false
  end
  vars[k] = v
  return true
end

--- @param k any
--- @return any
function M.get(k)
  return vars[k]
end

return M
