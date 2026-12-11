--- @class my.keymap
local M = vim._defer_require("my.keymap", {})

local mode_infos = {
  ["io"] = {
    leader = "<C-M-F13>",
    wrap = function(rhs)
      local result = rhs()
      my.var.set("mode", nil)
      return result
    end,
  },
}

--- @class my.keymap.set.Opts: vim.keymap.set.Opts
--- @field trans? boolean

---@param modes string|string[] Mode "short-name" (see |nvim_set_keymap()|), or a list thereof.
---@param lhs string|string[]  Left-hand side |{lhs}| of the mapping, or a list thereof.
---@param rhs string|function  Right-hand side |{rhs}| of the mapping, can be a Lua function.
---@param opts? my.keymap.set.Opts
function M.set(modes, lhs, rhs, opts)
  vim.validate("lhs", lhs, { "string", "table" })
  lhs = type(lhs) == "string" and { lhs } or lhs --[[@as table<string>]]
  modes = type(modes) == "string" and { modes } or modes --[[@as table<string>]]
  local trans = true
  if opts then
    trans = opts.trans ~= false
    opts.trans = nil
  end
  if trans then
    for i, v in ipairs(lhs) do
      lhs[i] = my.key.to_term(v)
    end
  end
  for _, mode in ipairs(modes) do
    if mode == "io" then
      for _, l in ipairs(lhs) do
        local info = my.mode.get(mode)
        vim.keymap.set("i", info.key .. l, function()
          local r = rhs()
          my.mode.leave(mode)
          return r
        end, opts)
      end
    else
      vim.keymap.set(mode, lhs, rhs, opts)
    end
  end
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
        lhs[i] = my.key.to_term(v)
      end
    end
    opts.trans = nil
  end
  vim.keymap.del(modes, lhs, opts)
end

return M
