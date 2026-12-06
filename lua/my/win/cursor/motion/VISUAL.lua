--- @class my.win.cursor.motion.VISUAL
local M = {}
local api = vim.api
local fn = vim.fn

--- @param count integer
function M.paragraph_end(count)
  vim.validate("count", count, "number")
  count = math.floor(count)
  if count == 0 then
    return
  end
  local win = api.nvim_get_current_win()
  api.nvim_win_call(win, function()
    local view = fn.winsaveview()
    local _shared = my.win.cursor.motion._shared --[[@as my.win.cursor.motion._shared]]
    local compute_row = count < 0 and _shared.find_backward_paragraph_end or _shared.find_forward_paragraph_end
    local lnum = compute_row(math.abs(count))
    if not lnum then
      return
    end
    if count < 0 and lnum ~= 1 then
      lnum = lnum + 1
    end
    api.nvim_win_set_cursor(win, { lnum, view.curswant })
    fn.winrestview({ curswant = view.curswant })
  end)
end

--- @param count integer
function M.paragraph_start(count)
  vim.validate("count", count, "number")
  count = math.floor(count)
  if count == 0 then
    return
  end
  local win = api.nvim_get_current_win()
  api.nvim_win_call(win, function()
    local view = fn.winsaveview()
    local _shared = my.win.cursor.motion._shared --[[@as my.win.cursor.motion._shared]]
    local compute_row = count < 0 and _shared.find_backward_paragraph_start or _shared.find_forward_paragraph_start
    local lnum = compute_row(math.abs(count))
    if not lnum then
      return
    end
    local buf = api.nvim_win_get_buf(win)
    if count > 0 and lnum ~= api.nvim_buf_line_count(buf) then
      lnum = lnum - 1
    end
    api.nvim_win_set_cursor(win, { lnum, view.curswant })
    fn.winrestview({ curswant = view.curswant })
  end)
end

--- @param count integer
function M.word_start(count)
  if count < 0 then
    my.win.cursor.motion.NORMAL.word_start(count)
  else
  end
end

--- @param count integer
function M.word_end(count)
  if count > 0 then
    my.win.cursor.motion.NORMAL.word_end(count)
  else
  end
end

return M
