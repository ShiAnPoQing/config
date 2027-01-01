--- @class my.keymap
local M = vim._defer_require("my.keymap", {})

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
    if mode == "io" or mode == "co" then
      for _, l in ipairs(lhs) do
        local info = my.mode.get_info(mode)
        vim.keymap.set(info.pmode, info.leader .. l, function()
          local r = rhs()
          my.mode.stop(mode)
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

--- @param opts? my.keymap.Opts
function M.setup(opts)
  vim.validate("opts", opts, "table", true)
  opts = vim.deepcopy(opts or {})
end

-- local pending_keys
-- local release_count = 0
-- vim.ui_attach(vim.api.nvim_create_namespace("my_showcmd_watcher"), { ext_messages = true }, function(event, ...)
--   if event == "msg_showcmd" then
--     local content = ...
--     local text = content[1] and content[1][2] or ""
--     if text:match('^["%d]') then
--       pending_keys = text
--     else
--       release_count = release_count + 1
--       if release_count == 2 then
--         pending_keys = nil
--         release_count = 0
--       end
--     end
--   end
-- end)

-- local ns = vim.api.nvim_create_namespace("my.esc")
-- local last_typed
-- vim.on_key(function(_, t)
--   last_typed = vim.fn.keytrans(t)
-- end, ns)
--
-- local function normalize_keys(keys)
--   local _, chords = vim.keycode(keys, true)
--   keys = ""
--   for _, chord in ipairs(chords or {}) do
--     keys = keys .. chord.keys
--   end
--   return keys
-- end
--
-- --- @param trigger string
-- --- @return boolean
-- function M.cancel(trigger)
--   if not last_typed then
--     return false
--   end
--   trigger = normalize_keys(trigger)
--   if #last_typed < #trigger then
--     return false
--   end
--   if not vim.endswith(last_typed, trigger) then
--     return false
--   end
--   if last_typed == trigger then
--     if vim.v.count > 0 then
--       return true
--     end
--     return false
--   end
--   return true
-- end
--
-- _G.a = {}
-- --- @param trigger string
-- --- @return boolean
-- function M.rollback(trigger)
--   if not last_typed then
--     return false
--   end
--   trigger = normalize_keys(trigger)
--   if not vim.endswith(last_typed, trigger) then
--     return false
--   end
--   if last_typed == trigger then
--     table.insert(_G.a, pending_keys)
--     if pending_keys ~= nil then
--       local remain_keys = pending_keys:sub(1, -2)
--       if remain_keys == "" then
--         pending_keys = nil
--         release_count = 0
--         return false
--       end
--       vim.api.nvim_feedkeys(remain_keys, "n", false)
--       return true
--     end
--     return false
--   end
--   vim.api.nvim_feedkeys(tostring(vim.v.count), "n", false)
--   local _, chords = vim.keycode(last_typed:sub(1, -#trigger - 1), true)
--   chords = chords or {}
--   table.remove(chords, #chords)
--   for _, chord in ipairs(chords or {}) do
--     vim.api.nvim_feedkeys(chord.key, "mt", false)
--   end
--   return true
-- end

return M
