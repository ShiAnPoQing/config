--- @class my.win.cursor
--- @field motion my.win.cursor.motion
local M = my.module.defer_require("my.win.cursor", {
  motion = {
    scope = true,
  },
})

--- @param pattern string
--- @return boolean
function M.at_pattern(pattern)
  vim.validate("pattern", pattern, "string")
  local win = vim.api.nvim_get_current_win()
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

--- @param pattern string
--- @return boolean
function M.at_pattern_start(pattern)
  vim.validate("pattern", pattern, "string")
  local win = vim.api.nvim_get_current_win()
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

--- @param pattern string
--- @return boolean
function M.at_pattern_end(pattern)
  vim.validate("pattern", pattern, "string")
  local win = vim.api.nvim_get_current_win()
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

--- @return boolean
function M.at_word()
  return M.at_pattern(word_pattern)
end

--- @return boolean
function M.at_word_start()
  return M.at_pattern_start(word_pattern)
end

--- @return boolean
function M.at_word_end()
  return M.at_pattern_end(word_pattern)
end

--- @return boolean
function M.at_WORD()
  return M.at_pattern(WORD_pattern)
end

--- @return boolean
function M.at_WORD_start()
  return M.at_pattern_start(WORD_pattern)
end

--- @return boolean
function M.at_WORD_end()
  return M.at_pattern_end(WORD_pattern)
end

--- @param pattern string
--- @param opts? my.buf.search.Opts
--- @return my.buf.search.Result[]
function M.search(pattern, opts)
  local win = vim.api.nvim_get_current_win()
  return my.buf.search(vim.api.nvim_win_get_buf(win), pattern, vim.api.nvim_win_get_cursor(win), opts)
end

--- @param opts? my.buf.search.Opts
--- @return my.buf.search.Result[]
function M.search_word(opts)
  return M.search(word_pattern, opts)
end

--- @param opts? my.buf.search.Opts
--- @return my.buf.search.Result[]
function M.search_WORD(opts)
  return M.search(WORD_pattern, opts)
end

--- @class my.win.cursor.search_cword.Opts
--- @field kind? "byte"|"char"

--- @param opts? my.win.cursor.search_cword.Opts
function M.search_cword(opts)
  vim.validate("opts", opts, "table", true)
  opts = opts or {}
  local win = vim.api.nvim_get_current_win()
  local cursor = vim.api.nvim_win_get_cursor(win)
  return my.buf.search(vim.api.nvim_win_get_buf(win), word_pattern, cursor, {
    strict = false,
    finish = cursor,
    kind = opts.kind,
  })[1]
end

--- @param opts? my.win.cursor.search_cword.Opts
function M.search_cWORD(opts)
  vim.validate("opts", opts, "table", true)
  opts = opts or {}
  local win = vim.api.nvim_get_current_win()
  local cursor = vim.api.nvim_win_get_cursor(win)
  return my.buf.search(vim.api.nvim_win_get_buf(win), WORD_pattern, cursor, {
    finish = cursor,
    kind = opts.kind,
  })[1]
end

--- @class my.win.cursor.update.Opts
--- @field mcursor? boolean
--- @field follow? boolean nil: follow vim.bo[buf].follow, false: force no follow, true: force no follow

--- @param get_cursor fun(cursor: [integer, integer], id: integer): [integer, integer]
--- @param opts? my.win.cursor.update.Opts
function M.update(get_cursor, opts)
  vim.validate("get_cursor", get_cursor, "function")
  vim.validate("opts", opts, "table", true)
  opts = opts or {}
  local win = vim.api.nvim_get_current_win()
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

--- @param callback fun(cursor: [integer, integer])
function M.each(callback)
  vim.validate("callback", callback, "function")
  local win = vim.api.nvim_get_current_win()
  local cursor = vim.api.nvim_win_get_cursor(win)
  callback(cursor)
  local buf = vim.api.nvim_win_get_buf(win)
  my.buf.mcursor.each(buf, function(c)
    callback(c)
  end)
end

return M
