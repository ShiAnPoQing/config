--- @class my._win.cursor.motion.OPERATOR
--- @field paragraph_start fun(count: integer)
--- @field paragraph_end fun(count: integer)

--- @class my.win.cursor.motion.OPERATOR
local M = {}

--- @param win integer
--- @param count integer
function M.paragraph_start(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  count = math.floor(count)
  if count == 0 then
    return
  end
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
end

function M.forward_paragraph_end()
  local shared = my.win.cursor.motion._shared --[[@as my.win.cursor.motion._shared]]
  local lnum = shared.find_forward_paragraph_end(vim.v.count1)
  if not lnum then
    return
  end
  vim.api.nvim_buf_set_mark(0, "[", vim.fn.line("."), vim.fn.col("."))
  vim.api.nvim_buf_set_mark(0, "]", lnum, vim.fn.col("."))
  vim.cmd("normal! `[V`]")
end

function M.backward_paragraph_start()
  local shared = my.win.cursor.motion._shared --[[@as my.win.cursor.motion._shared]]
  local lnum = shared.find_backward_paragraph_start(vim.v.count1)
  if not lnum then
    return
  end
  vim.api.nvim_buf_set_mark(0, "[", vim.fn.line("."), vim.fn.col("."))
  vim.api.nvim_buf_set_mark(0, "]", lnum, vim.fn.col("."))
  vim.cmd("normal! `[V`]")
end

function M.backward_paragraph_end()
  local shared = my.win.cursor.motion._shared --[[@as my.win.cursor.motion._shared]]
  local backward_paragraph_start_lnum = shared.find_backward_paragraph_start(1, vim.fn.line(".") + 1)
  local lnum = shared.find_backward_paragraph_end(vim.v.count1)
  if not lnum then
    return
  end
  local start_line = vim.fn.line(".")
  if start_line == backward_paragraph_start_lnum then
    start_line = start_line - 1
  end
  vim.api.nvim_buf_set_mark(0, "[", start_line, vim.fn.col("."))
  vim.api.nvim_buf_set_mark(0, "]", lnum + 1, vim.fn.col("."))
  vim.cmd("normal! `[V`]")
end

return M
