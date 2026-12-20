--- @class (private) my.option
local M = vim._defer_require("my.option", {})

--- @alias my.option.Scope "global"|"buffer"|"window"|"tabpage"

--- @class my.option.Spec
--- @field scope my.option.Scope[]
--- @field type string
--- @field values? any[]
--- @field default any
--- @field on_set? fun(a, b, c, d)
--- @field on_get? fun(a, b, c, d)
--- @field desc? string
--- @field immutable? boolean

--- @type table<string, my.option.Spec>
local option_specs = {
  env = {
    type = "string",
    scope = { "global" },
    default = "pro",
    on_set = function(_, _, _, v)
      my.env.set(vim.api.nvim_create_namespace(v))
    end,
  },
  scroll_only = {
    type = "boolean",
    scope = { "window" },
    default = nil,
  },
  cross_line = {
    type = "boolean",
    scope = { "window" },
    default = true,
  },
}

--- @param k any
--- @return boolean
local function check_option_name(k)
  if not option_specs[k] then
    vim.notify(string.format('my.option: Unknown option: "%s"', k), vim.log.levels.ERROR)
    return false
  end
  return true
end

local scopes = {
  ["go"] = "global",
  ["bo"] = "buffer",
  ["wo"] = "window",
  ["to"] = "tabpage",
}

local vim_scopes = {
  ["o"] = "g",
  ["go"] = "g",
  ["bo"] = "b",
  ["wo"] = "w",
  ["to"] = "t",
}

--- @param k any
--- @param scope any
--- @return boolean
local function check_option_scope(k, scope)
  if not vim.list_contains(option_specs[k].scope or {}, scopes[scope]) then
    vim.notify(string.format('my.option: "%s" is not a %s option', k, scopes[scope]), vim.log.levels.ERROR)
    return false
  end
  return true
end

--- @param scope string,
--- @param k any
--- @param v any
--- @return boolean
local function check_option_value(scope, k, v)
  if not check_option_name(k) then
    return false
  end
  if not check_option_scope(k, scope) then
    return false
  end
  if type(v) ~= option_specs[k].type then
    vim.notify(
      string.format('my.option: Invalid "%s": expected a valid type, got %s', k, type(v)),
      vim.log.levels.ERROR
    )
    return false
  end
  if not option_specs[k].values then
    return true
  end
  if not vim.list_contains(option_specs[k].values, v) then
    vim.notify(
      string.format('my.option: Invalid "%s": expected one of %s, got %s', k, vim.inspect(option_specs[k].values), v),
      vim.log.levels.ERROR
    )
    return false
  end

  return true
end

--- @param scope string
--- @param handle false|integer
--- @param k any
--- @param v any
function M.set(scope, handle, k, v)
  if not check_option_value(scope, k, v) then
    return
  end
  scope = vim_scopes[scope]
  if handle then
    local vars = my[scope][handle]._options or {}
    if vars[k] == v then
      return
    end
    vars[k] = v
    my[scope][handle]._options = vars
  else
    local vars = my[scope]._options or {}
    if vars[k] == v then
      return
    end
    vars[k] = v
    my[scope]._options = vars
  end
  if option_specs[k].on_set then
    option_specs[k].on_set(scope, handle, k, v)
  end
  return true
end

--- @param scope string
--- @param handle false|integer
--- @param k any
--- @return any
function M.get(scope, handle, k)
  if not check_option_name(k) then
    return nil
  end
  scope = vim_scopes[scope]
  if handle then
    if my[scope][handle]._options == nil then
      return nil
    end
    return my[scope][handle]._options[k]
  else
    if my[scope]._options == nil then
      return nil
    end
    return my[scope]._options[k]
  end
end

return M
