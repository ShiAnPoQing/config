--- @class my._win.cursor.motion.NORMAL
--- @field word_start fun(count: integer, opts?: my.win.cursor.motion.word.Opts)
--- @field word_end fun(count: integer, opts?: my.win.cursor.motion.word.Opts)
--- @field WORD_start fun(count: integer, opts?: my.win.cursor.motion.word.Opts)
--- @field WORD_end fun(count: integer, opts?: my.win.cursor.motion.word.Opts)
--- @field non_blank_line_start fun(count: integer, opts?: my.win.cursor.motion.non_blank_line_start.Opts)
--- @field non_blank_line_end fun(count: integer, opts?: my.win.cursor.motion.non_blank_line_end.Opts)
--- @field line_start fun(count: integer, opts?: my.win.cursor.motion.line_start.Opts)
--- @field line_end fun(count: integer, opts?: my.win.cursor.motion.line_end.Opts)
--- @field paragraph_start fun(count: integer, opts?: my.win.cursor.motion.paragraph_start.Opts)
--- @field paragraph_end fun(count: integer, opts?: my.win.cursor.motion.paragraph_end.Opts)

--- @class my.win.cursor.motion.NORMAL
--- @field word_start fun(win: integer, count: integer, opts?: my.win.cursor.motion.word.Opts)
--- @field word_end fun(win: integer, count: integer, opts?: my.win.cursor.motion.word.Opts)
--- @field WORD_start fun(win: integer, count: integer, opts?: my.win.cursor.motion.word.Opts)
--- @field WORD_end fun(win: integer, count: integer, opts?: my.win.cursor.motion.word.Opts)
--- @field non_blank_line_start fun(win: integer, count: integer, opts?: my.win.cursor.motion.non_blank_line_start.Opts)
--- @field non_blank_line_end fun(win: integer, count: integer, opts?: my.win.cursor.motion.non_blank_line_end.Opts)
--- @field line_start fun(win: integer, count: integer, opts?: my.win.cursor.motion.line_start.Opts)
--- @field line_end fun(win: integer, count: integer, opts?: my.win.cursor.motion.line_end.Opts)
--- @field paragraph_start fun(win: integer, count: integer, opts?: my.win.cursor.motion.paragraph_start.Opts)
--- @field paragraph_end fun(win: integer, count: integer, opts?: my.win.cursor.motion.paragraph_end.Opts)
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

M.line_start = shared.create_line_motion({ col = 0 })

M.line_end = shared.create_line_motion({
  prepare = function(ctx)
    local virtualedit = vim.wo[ctx.win].virtualedit
    return { onemore = virtualedit:find("onemore") and true }
  end,
  col = function(item, ctx)
    local line = item.line
    local data = ctx.data
    return data.onemore and #line or #line - #my.util.str_char_at(line, #line)
  end,
})

M.non_blank_line_start = shared.create_line_motion({
  prepare = function()
    if M._is_insert_mode_call_non_blank_line_end then
      vim.cmd("normal! l")
    end
    return {}
  end,
  col = function(item, ctx)
    local opts = ctx.opts --[[@as my.win.cursor.motion.non_blank_line_start.Opts]]
    local line = item.line
    local col = item.col
    local target = line:find("%S") or 1
    target = target - 1
    return opts.smart and target == col and 0 or target
  end,
})

M.non_blank_line_end = shared.create_line_motion({
  col = function(item, ctx)
    local opts = ctx.opts --[[@as my.win.cursor.motion.non_blank_line_end.Opts]]
    local line = item.line
    local col = item.col
    local target = line:find("(%S)%s*$") or math.max(1, #line)
    target = target - 1
    if opts.smart and target == col then
      if math.max(#line - 1, 0) == target then
        target = #line
      else
        target = math.max(#line - 1, 0)
      end
    end
    return target
  end,
})

--- @param win integer
--- @param count integer
function M.paragraph_start(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  count = math.floor(count)
  if count == 0 then
    return
  end
  local view = fn.winsaveview()
  local compute_row = count < 0 and shared.find_backward_paragraph_start or shared.find_forward_paragraph_start
  local lnum = compute_row(math.abs(count))
  if not lnum then
    return
  end
  api.nvim_win_set_cursor(win, { lnum, view.curswant })
  fn.winrestview({ curswant = view.curswant })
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
  local view = fn.winsaveview()
  local compute_row = count < 0 and shared.find_backward_paragraph_end or shared.find_forward_paragraph_end
  local lnum = compute_row(math.abs(count))
  if not lnum then
    return
  end
  api.nvim_win_set_cursor(win, { lnum, view.curswant })
  fn.winrestview({ curswant = view.curswant })
end

return M
