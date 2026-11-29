--- @class my._win.cursor.motion.INSERT
--- @field backward_word_start fun()
--- @field backward_WORD_start fun()
--- @field backward_word_end fun()
--- @field backward_WORD_end fun()
--- @field forward_word_start fun()
--- @field forward_WORD_start fun()
--- @field forward_word_end fun()
--- @field forward_WORD_end fun()

--- @class my.win.cursor.motion.INSERT
local M = {}

local patterns = {
  word = {
    pattern = [[\(\%(\%(\k\)\@!\S\)\+\)\|\(\k\+\)]],
  },
  WORD = {
    pattern = [[\S\+]],
  },
}

local function match_prev_word(buf, cursor, pattern)
  local match = my.buf.match(buf, cursor, pattern, { start_kind = "boundary", count = -1 })[1]
  if match and match.end_col == cursor[2] then
    match = my.buf.match(buf, { match.row, match.col }, pattern, { start_kind = "boundary", count = -1 })[1]
  end
  return match
end

local function backward_word_end(win, name)
  local cursor = vim.api.nvim_win_get_cursor(win)
  local buf = vim.api.nvim_win_get_buf(win)
  local match = match_prev_word(buf, cursor, patterns[name].pattern)
  if not match then
    vim.api.nvim_win_set_cursor(win, { 1, 0 })
    return
  end
  vim.api.nvim_win_set_cursor(win, { match.row, match.end_col })
end

local function forward_word_end(win, name)
  local match_word
  if name == "word" then
    match_word = my.win.cursor.match_word
  elseif name == "WORD" then
    match_word = my.win.cursor.match_WORD
  end
  local match = match_word(win, { count = 1, strict = false, start_kind = "boundary" })[1]
  if not match then
    local buf = vim.api.nvim_win_get_buf(win)
    local buf_line_count = vim.api.nvim_buf_line_count(buf)
    local line = vim.api.nvim_buf_get_lines(buf, buf_line_count - 1, buf_line_count, false)[1]
    vim.api.nvim_win_set_cursor(win, { buf_line_count, #line })
    return
  end
  vim.api.nvim_win_set_cursor(win, { match.row, match.end_col })
end

local function match_next_word(buf, cursor, pattern)
  local match = my.buf.match(buf, cursor, pattern, { start_kind = "boundary", count = 1 })[1]
  if match and match.col == cursor[2] then
    match = my.buf.match(buf, { match.row, match.end_col }, pattern, { start_kind = "boundary", count = 1 })[1]
  end
  return match
end

local function forward_word_start(win, name)
  local cursor = vim.api.nvim_win_get_cursor(win)
  local buf = vim.api.nvim_win_get_buf(win)
  local match = match_next_word(buf, cursor, patterns[name].pattern)
  if not match then
    local buf_line_count = vim.api.nvim_buf_line_count(buf)
    local line = vim.api.nvim_buf_get_lines(buf, buf_line_count - 1, buf_line_count, false)[1]
    vim.api.nvim_win_set_cursor(win, { buf_line_count, #line })
    return
  end
  vim.api.nvim_win_set_cursor(win, { match.row, match.col })
end

local function backward_word_start(win, name)
  local match_word
  if name == "word" then
    match_word = my.win.cursor.match_word
  else
    match_word = my.win.cursor.match_WORD
  end
  local match = match_word(win, { count = -1, strict = false, start_kind = "boundary" })[1]
  if not match then
    vim.api.nvim_win_set_cursor(win, { 1, 0 })
    return
  end
  vim.api.nvim_win_set_cursor(win, { match.row, match.col })
end

--- @param win integer
function M.backward_word_end(win)
  vim.validate("win", win, "number")
  backward_word_end(win, "word")
end

--- @param win integer
function M.backward_WORD_end(win)
  vim.validate("win", win, "number")
  backward_word_end(win, "WORD")
end

--- @param win integer
function M.forward_word_end(win)
  vim.validate("win", win, "number")
  forward_word_end(win, "word")
end

--- @param win integer
function M.forward_WORD_end(win)
  vim.validate("win", win, "number")
  forward_word_end(win, "WORD")
end

--- @param win integer
function M.backward_word_start(win)
  vim.validate("win", win, "number")
  backward_word_start(win, "word")
end

--- @param win integer
function M.backward_WORD_start(win)
  vim.validate("win", win, "number")
  backward_word_start(win, "WORD")
end

--- @param win integer
function M.forward_word_start(win)
  vim.validate("win", win, "number")
  forward_word_start(win, "word")
end

--- @param win integer
function M.forward_WORD_start(win)
  vim.validate("win", win, "number")
  forward_word_start(win, "WORD")
end

return M
