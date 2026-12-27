--- @class my.win.cursor.motion.NORMAL
--- @field word_start fun(count: integer, opts?: my.win.cursor.motion.WordMotion.Opts)
--- @field word_end fun(count: integer, opts?: my.win.cursor.motion.WordMotion.Opts)
--- @field WORD_start fun(count: integer, opts?: my.win.cursor.motion.WordMotion.Opts)
--- @field WORD_end fun(count: integer, opts?: my.win.cursor.motion.WordMotion.Opts)
local M = {}
local shared = my.win.cursor.motion._shared --[[@as my.win.cursor.motion._shared]]
local api = vim.api
local fn = vim.fn

M.word_end = shared.create_word_motion(function(result)
  return vim.fn.strcharlen(result.text) - 1
end, "char")
M.WORD_end = shared.create_word_motion(function(result)
  return vim.fn.strcharlen(result.text) - 1
end, "char", true)
M.word_start = shared.create_word_motion(function()
  return 0
end, "char")
M.WORD_start = shared.create_word_motion(function()
  return 0
end, "char", true)

--- @param count integer
function M.paragraph_start(count)
  vim.validate("count", count, "number")
  count = math.floor(count)
  if count == 0 then
    return
  end
  local win = api.nvim_get_current_win()
  local view = fn.winsaveview()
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
  --- @param smart? boolean
  --- @return [integer, integer]
  local function compute_non_blank_line_start_pos(buf, lnum, cursor, smart)
    local line = api.nvim_buf_get_lines(buf, lnum - 1, lnum, false)[1]
    local col = line:find("%S") or 1
    col = col - 1
    if smart and col == cursor[2] and lnum == cursor[1] then
      col = 0
    end
    return { lnum, col }
  end

  --- @param buf integer
  --- @param lnum integer
  --- @param cursor [integer, integer]
  --- @param smart? boolean
  --- @return [integer, integer]
  local function compute_non_blank_line_end_pos(buf, lnum, cursor, smart)
    local line = api.nvim_buf_get_lines(buf, lnum - 1, lnum, false)[1]
    local col = line:find("(%S)%s*$") or math.max(1, #line)
    col = col - 1
    if smart and col == cursor[2] and lnum == cursor[1] then
      if math.max(#line - 1, 0) == col then
        col = #line
      else
        col = math.max(0, #line - 1)
      end
    end
    return { lnum, col }
  end

  --- @class my.win.cursor.LineMotion.Opts
  --- @field insert? boolean
  --- @field follow? boolean
  --- @field smart? boolean default true

  --- @param count integer
  --- @param opts? my.win.cursor.LineMotion.Opts
  function M.non_blank_line_start(count, opts)
    vim.validate("count", count, "number")
    vim.validate("opts", opts, "table", true)
    count = math.floor(count)
    opts = opts or {}
    local win = api.nvim_get_current_win()
    local buf = api.nvim_win_get_buf(win)
    local buf_line_count = api.nvim_buf_line_count(buf)
    local smart = opts.smart ~= false
    my.win[win].cursor.update(function(cursor)
      return compute_non_blank_line_start_pos(buf, clamp_line(cursor[1] + count, buf_line_count), cursor, smart)
    end, { mcursor = true, follow = opts.follow })
  end

  --- @param count integer
  --- @param opts? my.win.cursor.LineMotion.Opts
  function M.non_blank_line_end(count, opts)
    vim.validate("count", count, "number")
    vim.validate("opts", opts, "table", true)
    count = math.floor(count)
    opts = opts or {}
    local win = api.nvim_get_current_win()
    local buf = api.nvim_win_get_buf(win)
    local buf_line_count = api.nvim_buf_line_count(buf)
    local smart = opts.smart ~= false
    my.win[win].cursor.update(function(cursor)
      return compute_non_blank_line_end_pos(buf, clamp_line(cursor[1] + count, buf_line_count), cursor, smart)
    end, { mcursor = true, follow = opts.follow })
  end

  --- @param count integer
  --- @param opts? my.win.cursor.LineMotion.Opts
  function M.line_start(count, opts)
    vim.validate("count", count, "number")
    vim.validate("opts", opts, "table", true)
    count = math.floor(count)
    opts = opts or {}
    local win = api.nvim_get_current_win()
    local buf = api.nvim_win_get_buf(win)
    local buf_line_count = api.nvim_buf_line_count(buf)
    my.win[win].cursor.update(function(cursor)
      return { clamp_line(cursor[1] + count, buf_line_count), 0 }
    end, { mcursor = true, follow = opts.follow })
  end

  --- @param count integer
  --- @param opts? my.win.cursor.LineMotion.Opts
  function M.line_end(count, opts)
    vim.validate("count", count, "number")
    vim.validate("opts", opts, "table", true)
    count = math.floor(count)
    opts = opts or {}
    local win = api.nvim_get_current_win()
    local buf = api.nvim_win_get_buf(win)
    local buf_line_count = api.nvim_buf_line_count(buf)
    my.win[win].cursor.update(function(cursor)
      local lnum = clamp_line(cursor[1] + count, buf_line_count)
      local line = api.nvim_buf_get_lines(buf, lnum - 1, lnum, false)[1]
      return { lnum, math.max(#line - 1, 0) }
    end, { mcursor = true, follow = opts.follow })
  end
end

return M
