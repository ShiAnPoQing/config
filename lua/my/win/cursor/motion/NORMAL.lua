--- @class my.win.cursor.motion.NORMAL
--- @field word_start fun(count: integer, opts?: my.win.cursor.motion.WordMotion.Opts)
--- @field word_end fun(count: integer, opts?: my.win.cursor.motion.WordMotion.Opts)
--- @field WORD_start fun(count: integer, opts?: my.win.cursor.motion.WordMotion.Opts)
--- @field WORD_end fun(count: integer, opts?: my.win.cursor.motion.WordMotion.Opts)
local M = {}
local api = vim.api
local fn = vim.fn

do
  --- @type my.win.cursor.motion.PatternMotion.Config[]
  local configs = {
    {
      name = "word",
      pattern = [[\(\%(\%(\k\)\@!\S\)\+\)\|\(\k\+\)]],
      cursor_kind = "byte_index",
    },
    {
      name = "WORD",
      pattern = [[\S\+]],
      cursor_kind = "byte_index",
    },
  }

  local PatternMotion = my.win.cursor.motion.PatternMotion --[[@as my.win.cursor.motion.PatternMotion]]
  for _, pattern in pairs(configs) do
    local motion = PatternMotion:new(pattern)
    motion:build(function(ctx)
      M[ctx.name] = ctx.motion
    end)
  end
end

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

do
  --- @param line integer
  --- @param max_line integer
  --- @return integer
  local function clamp_line(line, max_line)
    return math.max(0, math.min(max_line, line))
  end

  --- @param buf integer
  --- @param lnum integer
  --- @param cursor [integer, integer]
  --- @return [integer, integer]
  local function compute_non_blank_line_start_pos(buf, lnum, cursor)
    local line = api.nvim_buf_get_lines(buf, lnum - 1, lnum, false)[1]
    local col = line:find("%S") or 1
    col = col - 1
    if col == cursor[2] and lnum == cursor[1] then
      col = 0
    end
    return { lnum, col }
  end

  --- @param buf integer
  --- @param lnum integer
  --- @param cursor [integer, integer]
  --- @return [integer, integer]
  local function compute_non_blank_line_end_pos(buf, lnum, cursor)
    local line = api.nvim_buf_get_lines(buf, lnum - 1, lnum, false)[1]
    local col = line:find("(%S)%s*$") or math.max(1, #line)
    col = col - 1
    if col == cursor[2] and lnum == cursor[1] then
      col = math.max(0, #line - 1)
    end
    return { lnum, col }
  end

  --- @param count integer
  function M.non_blank_line_start(count)
    vim.validate("count", count, "number")
    count = math.floor(count)
    local win = api.nvim_get_current_win()
    local buf = api.nvim_win_get_buf(win)
    local buf_line_count = api.nvim_buf_line_count(buf)
    my.win.cursor.update(win, function(cursor)
      return compute_non_blank_line_start_pos(buf, clamp_line(cursor[1] + count, buf_line_count), cursor)
    end, true)
  end

  --- @param count integer
  function M.non_blank_line_end(count)
    vim.validate("count", count, "number")
    count = math.floor(count)
    local win = api.nvim_get_current_win()
    local buf = api.nvim_win_get_buf(win)
    local buf_line_count = api.nvim_buf_line_count(buf)
    my.win.cursor.update(win, function(cursor)
      return compute_non_blank_line_end_pos(buf, clamp_line(cursor[1] + count, buf_line_count), cursor)
    end, true)
  end

  --- @param count integer
  function M.line_start(count)
    vim.validate("count", count, "number")
    count = math.floor(count)
    local win = api.nvim_get_current_win()
    local buf = api.nvim_win_get_buf(win)
    local buf_line_count = api.nvim_buf_line_count(buf)
    my.win.cursor.update(win, function(cursor)
      return { clamp_line(cursor[1] + count, buf_line_count), 0 }
    end, true)
  end

  --- @param count integer
  function M.line_end(count)
    vim.validate("count", count, "number")
    count = math.floor(count)
    local win = api.nvim_get_current_win()
    local buf = api.nvim_win_get_buf(win)
    local buf_line_count = api.nvim_buf_line_count(buf)
    my.win.cursor.update(win, function(cursor)
      local lnum = clamp_line(cursor[1] + count, buf_line_count)
      local line = api.nvim_buf_get_lines(buf, lnum - 1, lnum, false)[1]
      return { lnum, math.max(#line - 1, 0) }
    end, true)
  end
end

return M
