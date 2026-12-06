--- @class my.win.cursor.motion.NORMAL
local M = {}
local api = vim.api
local fn = vim.fn

--- @param count integer
function M.paragraph_start(count)
  vim.validate("count", count, "number")
  count = math.floor(count)
  if count == 0 then
    return
  end
  local win = api.nvim_get_current_win()
  local view = fn.winsaveview()
  local shared = my.win.cursor.motion._shared --[[@as my.win.cursor.motion._shared]]
  local compute_row = count < 0 and shared.find_backward_paragraph_start or shared.find_forward_paragraph_start
  local lnum = compute_row(math.abs(count))
  if not lnum then
    return
  end
  api.nvim_win_set_cursor(win, { lnum, view.curswant })
  fn.winrestview({ curswant = view.curswant })
end

--- @param count integer
function M.paragraph_end(count)
  vim.validate("count", count, "number")
  count = math.floor(count)
  if count == 0 then
    return
  end
  local win = api.nvim_get_current_win()
  local view = fn.winsaveview()
  local shared = my.win.cursor.motion._shared --[[@as my.win.cursor.motion._shared]]
  local compute_row = count < 0 and shared.find_backward_paragraph_end or shared.find_forward_paragraph_end
  local lnum = compute_row(math.abs(count))
  if not lnum then
    return
  end
  api.nvim_win_set_cursor(win, { lnum, view.curswant })
  fn.winrestview({ curswant = view.curswant })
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
  if not match then
    local buf_line_count = api.nvim_buf_line_count(buf)
    local line = api.nvim_buf_get_lines(buf, buf_line_count - 1, buf_line_count, false)[1]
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
  if match and match.row == start[1] and match.col == start[2] then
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
  if match and match.row == start[1] and match.end_col == start[2] + 1 then
    match = pattern.search(buf, start, { count = 1 })[1]
  end
  if not match then
    local buf_line_count = api.nvim_buf_line_count(buf)
    local line = api.nvim_buf_get_lines(buf, buf_line_count - 1, buf_line_count, false)[1]
    return { buf_line_count, #line }
  end
  return { match.row, match.end_col - 1 }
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
  api.nvim_win_set_cursor(win, compute_pos(buf, api.nvim_win_get_cursor(win), pattern))
  if my.buf.mcursor.exist(buf) and vim.bo.follow then
    my.buf.mcursor.update(buf, function(mcursor)
      return compute_pos(buf, mcursor, pattern)
    end)
  end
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
  api.nvim_win_set_cursor(win, compute_pos(buf, api.nvim_win_get_cursor(win), pattern))
  if my.buf.mcursor.exist(buf) and vim.bo.follow then
    my.buf.mcursor.update(buf, function(mcursor)
      return compute_pos(buf, mcursor, pattern)
    end)
  end
end

--- @param count integer
function M.word_start(count)
  vim.validate("count", count, "number")
  word_start(api.nvim_get_current_win(), count, patterns["word"])
end

--- @param count integer
function M.WORD_start(count)
  vim.validate("count", count, "number")
  word_start(api.nvim_get_current_win(), count, patterns["WORD"])
end

--- @param count integer
function M.word_end(count)
  vim.validate("count", count, "number")
  word_end(api.nvim_get_current_win(), count, patterns["word"])
end

--- @param count integer
function M.WORD_end(count)
  vim.validate("count", count, "number")
  word_end(api.nvim_get_current_win(), count, patterns["WORD"])
end

function M.line_start()
  local win = api.nvim_get_current_win()
  local cursor = api.nvim_win_get_cursor(win)
  local buf = api.nvim_win_get_buf(win)
  api.nvim_win_set_cursor(win, { cursor[1], 0 })
  if my.buf.mcursor.exist(buf) and vim.bo.follow then
    my.buf.mcursor.update(buf, function(mcursor)
      return { mcursor[1], 0 }
    end)
  end
end

function M.line_end()
  local win = api.nvim_get_current_win()
  local buf = api.nvim_win_get_buf(win)
  local cursor = api.nvim_win_get_cursor(win)
  local line = api.nvim_buf_get_lines(buf, cursor[1] - 1, cursor[1], false)[1]
  api.nvim_win_set_cursor(win, { cursor[1], math.max(#line - 1, 0) })
  if my.buf.mcursor.exist(buf) and vim.bo.follow then
    my.buf.mcursor.update(buf, function(mcursor)
      local _line = api.nvim_buf_get_lines(buf, mcursor[1] - 1, mcursor[1], false)[1]
      return { mcursor[1], math.max(#_line - 1, 0) }
    end)
  end
end

--- @param buf integer
--- @param cursor [integer, integer]
--- @return integer
local function compute_non_blank_line_start_pos(buf, cursor)
  local line = api.nvim_buf_get_lines(buf, cursor[1] - 1, cursor[1], false)[1]
  local col = line:find("%S") or 1
  col = col - 1
  if col == cursor[2] then
    col = 0
  end
  return col
end

function M.non_blank_line_start()
  local win = api.nvim_get_current_win()
  local buf = api.nvim_win_get_buf(win)
  local cursor = api.nvim_win_get_cursor(win)
  api.nvim_win_set_cursor(win, { cursor[1], compute_non_blank_line_start_pos(buf, cursor) })
  if my.buf.mcursor.exist(buf) and vim.bo.follow then
    my.buf.mcursor.update(buf, function(mcursor)
      return { mcursor[1], compute_non_blank_line_start_pos(buf, mcursor) }
    end)
  end
end

--- @param buf integer
--- @param cursor [integer, integer]
--- @return integer
local function compute_non_blank_line_end_col(buf, cursor)
  local line = api.nvim_buf_get_lines(buf, cursor[1] - 1, cursor[1], false)[1]
  local col = line:find("(%S)%s*$") or math.max(1, #line)
  col = col - 1
  if col == cursor[2] then
    col = math.max(0, #line - 1)
  end
  return col
end

function M.non_blank_line_end()
  local win = api.nvim_get_current_win()
  local buf = api.nvim_win_get_buf(win)
  local cursor = api.nvim_win_get_cursor(win)
  api.nvim_win_set_cursor(win, { cursor[1], compute_non_blank_line_end_col(buf, cursor) })
  if my.buf.mcursor.exist(buf) and vim.bo.follow then
    my.buf.mcursor.update(buf, function(mcursor)
      return { mcursor[1], compute_non_blank_line_end_col(buf, mcursor) }
    end)
  end
end

return M
