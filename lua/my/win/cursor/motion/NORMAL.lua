--- @class my._win.cursor.motion.NORMAL
--- @field word_start fun(count: integer)
--- @field word_end fun(count: integer)
--- @field WORD_start fun(count: integer)
--- @field WORD_end fun(count: integer)
--- @field line_start fun()
--- @field line_end fun()
--- @field non_blank_line_start fun()
--- @field non_blank_line_end fun()
--- @field paragraph_start fun(count: integer)
--- @field paragraph_end fun(count: integer)

--- @class my.win.cursor.motion.NORMAL
local M = {}
local api = vim.api
local fn = vim.fn

--- @param win integer
--- @param count integer
function M.paragraph_start(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  count = math.floor(count)
  if count == 0 then
    return
  end
  win = win == 0 and api.nvim_get_current_win() or win
  api.nvim_win_call(win, function()
    local view = fn.winsaveview()
    local _shared = my.win.cursor.motion._shared --[[@as my.win.cursor.motion._shared]]
    local compute_row = count < 0 and _shared.find_backward_paragraph_start or _shared.find_forward_paragraph_start
    local lnum = compute_row(math.abs(count))
    if not lnum then
      return
    end
    api.nvim_win_set_cursor(win, { lnum, view.curswant })
    fn.winrestview({ curswant = view.curswant })
  end)
end

--- @param win integer
--- @param count integer
local function paragraph_end(win, count)
  api.nvim_win_call(win, function()
    local view = fn.winsaveview()
    local _shared = my.win.cursor.motion._shared --[[@as my.win.cursor.motion._shared]]
    local compute_row = count < 0 and _shared.find_backward_paragraph_end or _shared.find_forward_paragraph_end
    local lnum = compute_row(math.abs(count))
    if not lnum then
      return
    end
    api.nvim_win_set_cursor(win, { lnum, view.curswant })
    fn.winrestview({ curswant = view.curswant })
  end)
end

--- @param win integer
--- @param count integer
function M.paragraph_end(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  count = math.floor(count)
  if count == 0 then
    return
  end
  win = win == 0 and api.nvim_get_current_win() or win
  paragraph_end(win, count)
end

local patterns = {
  word = {
    search = function(buf, start, opts)
      return my.buf.search_word(buf, start, opts)
    end,
  },
  WORD = {
    search = function(buf, start, opts)
      return my.buf.search_WORD(buf, start, opts)
    end,
  },
}

--- @param buf integer
--- @param start [integer, integer]
--- @param pattern table
--- @return [integer, integer]
local function compute_forward_word_start_pos(buf, start, pattern)
  local match = pattern.search(buf, start, { count = 1 })[1]
  if match and match.col == start[2] then
    match = pattern.search(buf, { match.row, match.end_col }, { count = 1 })[1]
  end
  if not match then
    local buf_line_count = vim.api.nvim_buf_line_count(buf)
    local line = vim.api.nvim_buf_get_lines(buf, buf_line_count - 1, buf_line_count, false)[1]
    return { buf_line_count, #line }
  end
  return { match.row, match.col }
end

--- @param buf integer
--- @param start [integer, integer]
--- @param pattern table
--- @return [integer, integer]
local function compute_backward_word_start_pos(buf, start, pattern)
  local match = pattern.search(buf, start, { count = -1, strict = false })[1]
  if match and match.col == start[2] then
    match = pattern.search(buf, start, { count = -1 })[1]
  end
  return match and { match.row, match.col } or { 1, 0 }
end

--- @param buf integer
--- @param start [integer, integer]
--- @param pattern table
--- @return [integer, integer]
local function compute_backward_word_end_pos(buf, start, pattern)
  local match = pattern.search(buf, start, { count = -1 })[1]
  if not match then
    return { 1, 0 }
  end
  return { match.row, match.end_col - 1 }
end

--- @param buf integer
--- @param start [integer, integer]
--- @param pattern table
--- @return [integer, integer]
local function compute_forward_word_end_pos(buf, start, pattern)
  local match = pattern.search(buf, start, { count = 1, strict = false })[1]
  if match and match.end_col == start[2] + 1 then
    match = pattern.search(buf, start, { count = 1 })[1]
  end
  if not match then
    local buf_line_count = vim.api.nvim_buf_line_count(buf)
    local line = vim.api.nvim_buf_get_lines(buf, buf_line_count - 1, buf_line_count, false)[1]
    return { buf_line_count, #line }
  end
  return { match.row, match.end_col - 1 }
end

--- @param win integer
--- @param buf integer
--- @param get_cursor fun(cursor: [integer, integer, integer]): [integer, integer]
local function update_cursors(win, buf, get_cursor)
  local main_cursor = vim.api.nvim_win_get_cursor(win)
  local cursors = {}
  if my.multicursor.active() and vim.bo[buf].follow then
    cursors = my.multicursor.get(buf, 0, -1)
    my.multicursor.clear(buf, 0, -1)
  end
  table.insert(cursors, 1, { -1, main_cursor[1] - 1, main_cursor[2] })
  for _, cursor in ipairs(cursors) do
    local pos = get_cursor(cursor)
    if cursor[1] == -1 then
      vim.api.nvim_win_set_cursor(win, pos)
    else
      vim.api.nvim_buf_set_extmark(buf, my.multicursor.ns, pos[1] - 1, pos[2], {})
    end
  end
end

--- @param win integer
--- @param count integer
--- @param pattern table
local function word_end(win, count, pattern)
  count = math.floor(count)
  if count == 0 then
    return
  end
  local buf = api.nvim_win_get_buf(win)
  local compute_pos = count > 0 and compute_forward_word_end_pos or compute_backward_word_end_pos
  update_cursors(win, buf, function(cursor)
    return compute_pos(buf, { cursor[2] + 1, cursor[3] }, pattern)
  end)
end

--- @param win integer
--- @param count integer
--- @param pattern table
local function word_start(win, count, pattern)
  count = math.floor(count)
  if count == 0 then
    return
  end
  local buf = api.nvim_win_get_buf(win)
  local compute_pos = count > 0 and compute_forward_word_start_pos or compute_backward_word_start_pos
  update_cursors(win, buf, function(cursor)
    return compute_pos(buf, { cursor[2] + 1, cursor[3] }, pattern)
  end)
end

--- @param win integer
--- @param count integer
function M.word_start(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  word_start(win, count, patterns["word"])
end

--- @param win integer
--- @param count integer
function M.WORD_start(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  word_start(win, count, patterns["WORD"])
end

--- @param win integer
--- @param count integer
function M.word_end(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  word_end(win, count, patterns["word"])
end

--- @param win integer
--- @param count integer
function M.WORD_end(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  word_end(win, count, patterns["WORD"])
end

return M
