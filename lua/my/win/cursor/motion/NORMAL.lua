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
local function paragraph_start(win, count)
  api.nvim_win_call(win, function()
    local view = fn.winsaveview()
    local _shared = my.motion._shared --[[@as my.win.cursor.motion._shared]]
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
function M.paragraph_start(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  count = math.floor(count)
  if count == 0 then
    return
  end
  win = win == 0 and api.nvim_get_current_win() or win
  paragraph_start(win, count)
end

--- @param win integer
--- @param count integer
local function paragraph_end(win, count)
  api.nvim_win_call(win, function()
    local view = fn.winsaveview()
    local _shared = my.motion._shared --[[@as my.win.cursor.motion._shared]]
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

--- @param win integer
--- @param count integer
function M.word_end(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  count = math.floor(count)
  if count > 0 then
    vim.cmd("normal! e")
  else
    vim.cmd("normal! ge")
  end
end

--- @param win integer
--- @param count integer
function M.word_start(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  count = math.floor(count)
  if count > 0 then
    vim.cmd("normal! w")
  else
    vim.cmd("normal! b")
  end
end

--- @param win integer
--- @param count integer
function M.WORD_end(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  count = math.floor(count)
  if count > 0 then
    vim.cmd("normal! E")
  else
    vim.cmd("normal! gE")
  end
end

--- @param win integer
--- @param count integer
function M.WORD_start(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  count = math.floor(count)
  if count > 0 then
    vim.cmd("normal! W")
  else
    vim.cmd("normal! B")
  end
end

return M
