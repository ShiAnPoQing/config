--- @class my.win.cursor
--- @field motion my.win.cursor.motion
local M = my.module.defer_require("my.win.cursor", {
  motion = {
    scope = true,
  },
})
local api = vim.api
local fn = vim.fn

--- @param pattern string
--- @return boolean
function M.at_pattern(pattern)
  vim.validate("pattern", pattern, "string")
  local win = api.nvim_get_current_win()
  return api.nvim_win_call(win, function()
    local col = fn.col(".")
    local word = fn.matchstrpos(api.nvim_get_current_line(), pattern, col - 1)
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
  local win = api.nvim_get_current_win()
  return api.nvim_win_call(win, function()
    local _, col = unpack(api.nvim_win_get_cursor(win))
    local r_line = api.nvim_get_current_line():reverse()

    local word = fn.matchstrpos(r_line, pattern, #r_line - col - 1)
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
  local win = api.nvim_get_current_win()
  return api.nvim_win_call(win, function()
    local _, col = unpack(api.nvim_win_get_cursor(win))
    local line = api.nvim_get_current_line()
    local word = fn.matchstrpos(line, pattern, col)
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
  local win = api.nvim_get_current_win()
  return my.buf.search(pattern, api.nvim_win_get_cursor(win), opts)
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
  local win = api.nvim_get_current_win()
  local cursor = api.nvim_win_get_cursor(win)
  return my.buf.search(word_pattern, cursor, {
    strict = false,
    finish = cursor,
    kind = opts.kind,
  })[1]
end

--- @param opts? my.win.cursor.search_cword.Opts
function M.search_cWORD(opts)
  vim.validate("opts", opts, "table", true)
  opts = opts or {}
  local win = api.nvim_get_current_win()
  local cursor = api.nvim_win_get_cursor(win)
  return my.buf.search(WORD_pattern, cursor, {
    finish = cursor,
    kind = opts.kind,
  })[1]
end

--- @param pos [integer, integer]
function M.set(pos)
  local win = vim.api.nvim_get_current_win()
  vim.api.nvim_win_set_cursor(win, pos)
end

--- @class my.win.cursor.update.Opts
--- @field mcursor? boolean default nil
--- @field follow? boolean nil: follow vim.bo[buf].follow, false: force no follow, true: force no follow

--- @param callback fun(cursor: [integer, integer], id: integer): [integer, integer]
--- @param opts? my.win.cursor.update.Opts
function M.update(callback, opts)
  vim.validate("get_cursor", callback, "function")
  vim.validate("opts", opts, "table", true)
  opts = opts or {}
  local win = api.nvim_get_current_win()
  local buf = api.nvim_win_get_buf(win)
  api.nvim_win_set_cursor(win, callback(api.nvim_win_get_cursor(win), -1))
  local mode = api.nvim_get_mode().mode
  local mcursor = opts.mcursor == true
  local follow = opts.follow
  local old_follow = vim.bo[buf].follow
  if mcursor and my.buf.mcursor.exist() and (follow ~= nil and follow or old_follow or mode == "i") then
    my.buf[buf].mcursor.update(function(cursor, id)
      return callback(cursor, id)
    end)
  end
  if follow ~= nil then
    vim.bo[buf].follow = old_follow
  end
end

--- @param callback fun(cursor: [integer, integer])
function M.each(callback)
  vim.validate("callback", callback, "function")
  local cursor = api.nvim_win_get_cursor(0)
  callback(cursor)
  my.buf.mcursor.each(function(c)
    callback(c)
  end)
end

--- @class my.win.cursor.get.Opts
--- @field mcursor? boolean default nil
--- @param opts? my.win.cursor.get.Opts
--- @return [integer, integer], ...
function M.get(opts)
  vim.validate("opts", opts, "table", true)
  vim.print("hao")
  opts = opts or {}
  local mcursor = opts.mcursor == true
  local win = vim.api.nvim_get_current_win()
  local cursors = { vim.api.nvim_win_get_cursor(win) }
  if mcursor then
    local buf = vim.api.nvim_win_get_buf(win)
    local mcursors = vim.api.nvim_buf_get_extmarks(buf, my.buf.mcursor.ns, 0, -1)
    for _, cursor in ipairs(mcursors) do
      table.insert(cursors, { cursor[2] + 1, cursor[3] })
    end
  end
  return unpack(cursors)
end

return M
