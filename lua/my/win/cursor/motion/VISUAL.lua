--- @class my._win.cursor.motion.VISUAL
--- @field paragraph_end fun(count: integer)
--- @field paragraph_start fun(count: integer)

--- @class my.win.cursor.motion.VISUAL
local M = {}
local api = vim.api
local fn = vim.fn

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
    local buf = api.nvim_win_get_buf(win)
    if count > 0 and lnum ~= api.nvim_buf_line_count(buf) then
      lnum = lnum - 1
    end
    api.nvim_win_set_cursor(win, { lnum, view.curswant })
    fn.winrestview({ curswant = view.curswant })
  end)
end

return M
