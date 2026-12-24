local submodules = {
  cursor = {
    scope = true,
  },
  scroll = {
    scope = true,
  },
}

--- @class my.win
--- @field cursor my.win.cursor
--- @field scroll my.win.scroll
--- @field [integer] my.win
local M = { _submodules = submodules }

local attach_cleaned

setmetatable(M, {
  __index = function(t, k)
    if type(k) == "number" then
      local win = k
      if not vim.api.nvim_win_is_valid(win) then
        vim.notify(string.format("my.win[%d]: Invalid win", win), vim.log.levels.ERROR)
        return nil
      end
      t[k] = my.module.wrap_callable(function(callback)
        return vim.api.nvim_win_call(win, callback)
      end, M)
      if not attach_cleaned then
        vim.api.nvim_create_autocmd("WinClosed", {
          callback = function(ev)
            if t[ev.win] then
              t[ev.win] = nil
            end
          end,
        })
        attach_cleaned = true
      end
      return t[k]
    end
    if not submodules[k] then
      return
    end
    local name = string.format("%s.%s", "my.win", k)
    t[k] = require(name)
    return t[k]
  end,
})

--- @class my.win.swap.Opts

--- @param win integer
--- @param opts? my.win.swap.Opts
function M.swap(win, opts)
  vim.validate("win", win, "number")
  vim.validate("opts", opts, "table", true)
end

--- @class my.win.swap_buf.Opts
--- @field win? integer

--- @param opts? my.win.swap_buf.Opts
function M.swap_buf(opts)
  vim.validate("opts", opts, "table", true)
end

function M.get() end

return M
