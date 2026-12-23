--- @class my._win.cursor
--- @field at_pattern fun(pattern: string): boolean
--- @field at_pattern_start fun(pattern: string): boolean
--- @field at_pattern_end fun(pattern: string): boolean
--- @field at_word fun(): boolean
--- @field at_word_start fun(): boolean
--- @field at_word_end fun(): boolean
--- @field at_WORD fun(): boolean
--- @field at_WORD_start fun(): boolean
--- @field at_WORD_end fun(): boolean
--- @field search fun(pattern: string, opts?: my.buf.search.Opts): my.buf.search.Result[]
--- @field search_word fun(opts?: my.buf.search.Opts): my.buf.search.Result[]
--- @field search_WORD fun(opts?: my.buf.search.Opts): my.buf.search.Result[]
--- @field search_cword fun(): my.buf.search.Result|nil
--- @field search_cWORD fun(): my.buf.search.Result|nil
--- @field motion my._win.cursor.motion

--- @class my.win.cursor
--- @field motion my.win.cursor.motion
local M = my.module.defer_require("my.win.cursor", {
  motion = {
    scope = true,
  },
})

--- @param win integer
--- @param pattern string
--- @return boolean
function M.at_pattern(win, pattern)
  vim.validate("win", win, "number")
  vim.validate("pattern", pattern, "string")
  return vim.api.nvim_win_call(win, function()
    local col = vim.fn.col(".")
    local word = vim.fn.matchstrpos(vim.api.nvim_get_current_line(), pattern, col - 1)
    local start = word[2]
    if start == -1 then
      return false
    end
    if start == col - 1 then
      return true
    end
    return false
  end)
end

--- @param win integer
--- @param pattern string
--- @return boolean
function M.at_pattern_start(win, pattern)
  vim.validate("win", win, "number")
  vim.validate("pattern", pattern, "string")
  return vim.api.nvim_win_call(win, function()
    local _, col = unpack(vim.api.nvim_win_get_cursor(win))
    local r_line = vim.api.nvim_get_current_line():reverse()

    local word = vim.fn.matchstrpos(r_line, pattern, #r_line - col - 1)
    local start = word[2]
    local end_ = word[3]
    if start ~= -1 then
      local _start = #r_line - start - 1
      local _end_ = #r_line - end_ + 1
      if _start == col and _end_ == _start + 1 then
        return true
      end
    end
    return false
  end)
end

--- @param win integer
--- @param pattern string
--- @return boolean
function M.at_pattern_end(win, pattern)
  vim.validate("win", win, "number")
  vim.validate("pattern", pattern, "string")
  return vim.api.nvim_win_call(win, function()
    local _, col = unpack(vim.api.nvim_win_get_cursor(win))
    local line = vim.api.nvim_get_current_line()

    local word = vim.fn.matchstrpos(line, pattern, col)
    local start = word[2]
    local end_ = word[3]
    if start ~= -1 then
      if start == col and end_ == start + 1 then
        return true
      end
    end
    return false
  end)
end

local word_pattern = [[\(\%(\%(\k\)\@!\S\)\+\)\|\(\k\+\)]]
local WORD_pattern = [[\S\+]]

--- @param win integer
--- @return boolean
function M.at_word(win)
  return M.at_pattern(win, word_pattern)
end

--- @param win integer
--- @return boolean
function M.at_word_start(win)
  return M.at_pattern_start(win, word_pattern)
end

--- @param win integer
--- @return boolean
function M.at_word_end(win)
  return M.at_pattern_end(win, word_pattern)
end

--- @param win integer
--- @return boolean
function M.at_WORD(win)
  return M.at_pattern(win, WORD_pattern)
end

--- @param win integer
--- @return boolean
function M.at_WORD_start(win)
  return M.at_pattern_start(win, WORD_pattern)
end

--- @param win integer
--- @return boolean
function M.at_WORD_end(win)
  return M.at_pattern_end(win, WORD_pattern)
end

--- @param win integer
--- @param pattern string
--- @param opts? my.buf.search.Opts
--- @return my.buf.search.Result[]
function M.search(win, pattern, opts)
  vim.validate("win", win, "number")
  return my.buf.search(vim.api.nvim_win_get_buf(win), pattern, vim.api.nvim_win_get_cursor(win), opts)
end

--- @param win integer
--- @param opts? my.buf.search.Opts
--- @return my.buf.search.Result[]
function M.search_word(win, opts)
  return M.search(win, word_pattern, opts)
end

--- @param win integer
--- @param opts? my.buf.search.Opts
--- @return my.buf.search.Result[]
function M.search_WORD(win, opts)
  return M.search(win, WORD_pattern, opts)
end

--- @class my.win.cursor.search_cword.Opts
--- @field kind? "byte"|"char"

--- @param win integer
--- @param opts? my.win.cursor.search_cword.Opts
function M.search_cword(win, opts)
  vim.validate("win", win, "number")
  opts = opts or {}
  local cursor = vim.api.nvim_win_get_cursor(win)
  return my.buf.search(vim.api.nvim_win_get_buf(win), word_pattern, cursor, {
    strict = false,
    finish = cursor,
    kind = opts.kind,
  })[1]
end

--- @param win integer
--- @param opts? my.win.cursor.search_cword.Opts
function M.search_cWORD(win, opts)
  vim.validate("win", win, "number")
  opts = opts or {}
  local cursor = vim.api.nvim_win_get_cursor(win)
  return my.buf.search(vim.api.nvim_win_get_buf(win), WORD_pattern, cursor, {
    finish = cursor,
    kind = opts.kind,
  })[1]
end

--- @class my.win.cursor.update.Opts
--- @field mcursor? boolean
--- @field follow? boolean nil: follow vim.bo[buf].follow, false: force no follow, true: force no follow

--- @param win integer
--- @param get_cursor fun(cursor: [integer, integer], id: integer): [integer, integer]
--- @param opts? my.win.cursor.update.Opts
function M.update(win, get_cursor, opts)
  vim.validate("win", win, "number")
  vim.validate("get_cursor", get_cursor, "function")
  vim.validate("opts", opts, "table", true)
  opts = opts or {}
  local buf = vim.api.nvim_win_get_buf(win)
  vim.api.nvim_win_set_cursor(win, get_cursor(vim.api.nvim_win_get_cursor(win), -1))
  local mode = vim.api.nvim_get_mode().mode
  local mcursor = opts.mcursor
  local follow = opts.follow
  local old_follow = vim.bo[buf].follow
  if mcursor and my.buf.mcursor.exist(buf) and (follow ~= nil and follow or old_follow or mode == "i") then
    my.buf.mcursor.update(buf, function(cursor, id)
      return get_cursor(cursor, id)
    end)
  end
  if follow ~= nil then
    vim.bo[buf].follow = old_follow
  end
end

--- @param win integer
--- @param callback fun(cursor: [integer, integer])
function M.each(win, callback)
  vim.validate("win", win, "number")
  vim.validate("callback", callback, "function")
  local cursor = vim.api.nvim_win_get_cursor(win)
  callback(cursor)
  local buf = vim.api.nvim_win_get_buf(win)
  my.buf.mcursor.each(buf, function(c)
    callback(c)
  end)
end

return M
