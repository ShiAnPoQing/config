--- @class my.keymap
--- @field key my.keymap.key
local M = vim._defer_require("my.keymap", {
  key = ..., --- @module 'my.keymap.key'
})

--- @class my.keymap.set.Opts: vim.keymap.set.Opts
--- @field trans? boolean

---@param modes string|string[] Mode "short-name" (see |nvim_set_keymap()|), or a list thereof.
---@param lhs string|string[]  Left-hand side |{lhs}| of the mapping, or a list thereof.
---@param rhs string|function  Right-hand side |{rhs}| of the mapping, can be a Lua function.
---@param opts? my.keymap.set.Opts
function M.set(modes, lhs, rhs, opts)
  vim.validate("lhs", lhs, { "string", "table" })
  lhs = type(lhs) == "table" and lhs or { lhs } --[[@as table<string>]]
  local trans = true
  if opts then
    trans = opts.trans ~= false
    opts.trans = nil
  end
  if trans then
    for i, v in ipairs(lhs) do
      lhs[i] = M.key.translate(v)
    end
  end
  vim.keymap.set(modes, lhs, rhs, opts)
end

--- @class my.keymap.del.Opts: vim.keymap.del.Opts
--- @field trans? boolean

---@param modes string|string[]
---@param lhs string|string[]
---@param opts? my.keymap.del.Opts
function M.del(modes, lhs, opts)
  vim.validate("lhs", lhs, { "string", "table" })
  lhs = type(lhs) == "table" and lhs or { lhs } --[[@as table<string>]]
  if opts then
    local trans = opts.trans ~= false
    if trans then
      for i, v in ipairs(lhs) do
        lhs[i] = M.key.translate(v)
      end
    end
    opts.trans = nil
  end
  vim.keymap.del(modes, lhs, opts)
end

return M
