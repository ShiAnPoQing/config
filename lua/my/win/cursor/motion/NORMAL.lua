--- @class my._win.cursor.motion.NORMAL

--- @class my.win.cursor.motion.NORMAL
local M = {}

--- @param win integer
--- @param count integer
function M.backward_paragraph_start(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  count = math.floor(count)
  local view = vim.fn.winsaveview()
  local _shared = my.motion._shared --[[@as my.win.cursor.motion._shared]]
  local lnum = _shared.find_backward_paragraph_start(vim.v.count1)
  if not lnum then
    return
  end
  vim.api.nvim_win_set_cursor(0, { lnum, view.curswant })
  vim.fn.winrestview({ curswant = view.curswant })
end

--- @param win integer
--- @param count integer
function M.backward_paragraph_end(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  count = math.floor(count)
  local view = vim.fn.winsaveview()
  local _shared = my.motion._shared --[[@as my.win.cursor.motion._shared]]
  local lnum = _shared.find_backward_paragraph_end(vim.v.count1)
  if not lnum then
    return
  end
  vim.api.nvim_win_set_cursor(0, { lnum, view.curswant })
  vim.fn.winrestview({ curswant = view.curswant })
end

--- @param win integer
--- @param count integer
function M.forward_paragraph_end(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  count = math.floor(count)
  local view = vim.fn.winsaveview()
  local _shared = my.motion._shared --[[@as my.win.cursor.motion._shared]]
  local lnum = _shared.find_forward_paragraph_end(vim.v.count1)
  if not lnum then
    return
  end
  vim.api.nvim_win_set_cursor(0, { lnum, view.curswant })
  vim.fn.winrestview({ curswant = view.curswant })
end

--- @param win integer
--- @param count integer
function M.forward_paragraph_start(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  count = math.floor(count)
  local view = vim.fn.winsaveview()
  local _shared = my.motion._shared --[[@as my.win.cursor.motion._shared]]
  local lnum = _shared.find_forward_paragraph_start(vim.v.count1)
  if not lnum then
    return
  end
  vim.api.nvim_win_set_cursor(0, { lnum, view.curswant })
  vim.fn.winrestview({ curswant = view.curswant })
end

return M
