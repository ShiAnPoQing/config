--- @class my._win.cursor.motion.SELECT
--- @field word_start fun(count: integer)
--- @field word_end fun(count: integer)
--- @field WORD_start fun(count: integer)
--- @field WORD_end fun(count: integer)
--- @field line_start fun()
--- @field line_end fun()
--- @field non_blank_line_start fun()
--- @field non_blank_line_end fun()

--- @class my.win.cursor.motion.SELECT
local M = {}

--- @param win integer
--- @param count integer
function M.word_start(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
end

--- @param win integer
--- @param count integer
function M.word_end(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
end

--- @param win integer
--- @param count integer
function M.WORD_start(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
end

--- @param win integer
--- @param count integer
function M.WORD_end(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
end

--- @param win integer
function M.line_start(win)
  vim.validate("win", win, "number")
end

--- @param win integer
function M.line_end(win)
  vim.validate("win", win, "number")
end

--- @param win integer
function M.non_blank_line_start(win)
  vim.validate("win", win, "number")
end

--- @param win integer
function M.non_blank_line_end(win)
  vim.validate("win", win, "number")
end

return M
