--- @class my.keymaps.set.Opts: vim.keymap.set.Opts
--- @field ft? string|string[]
--- @field exclude_ft? string|string[]
--- @field event? string|string[]
--- @field depend? string|string[]
--- @field trans? boolean

--- @class my.keymaps.del.Opts: vim.keymap.del.Opts

--- @class my.keymaps.set.Modes: my.keymaps.set.Opts
--- @field [integer] my.keymaps.set.Mode

--- @alias my.keymaps.set.Rhs string|fun(): any

--- @alias my.keymaps.set.Mode string|my.keymaps.set.Modes

--- @class my.keymaps.set.Spec: my.keymaps.set.Opts
--- @field [1] my.keymaps.set.Rhs
--- @field [2] my.keymaps.set.Mode

--- @class my.keymaps.set.Specs: my.keymaps.set.Opts
--- @field [integer] my.keymaps.set.Spec

--- @alias my.keymaps.set._Spec my.keymaps.set.Spec|my.keymaps.set.Specs

--- @class my.keymaps.del.Specs: vim.keymap.del.Opts
--- @field [integer] my.keymaps.del._Spec

--- @alias my.keymaps.del._Spec string|my.keymaps.del.Specs

--- @class my.keymaps
--- @field _core any
local M = my.module.defer_require("my.keymaps", { _core = true })

--- @param source table<string, my.keymaps.set._Spec>
function M.set(source, set)
  return M._core.set(source, set)
end

--- @param source table<string, my.keymaps.del._Spec>
function M.del(source)
  return M._core.del(source)
end

--- @param lhs? string
function M.get(lhs)
  return M._core.get(lhs)
end

return M
