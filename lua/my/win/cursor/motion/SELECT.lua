--- @class my._win.cursor.motion.SELECT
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

--- @class my.win.cursor.motion.SELECT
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
--- @param count integer
function M.line_start(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
end

--- @param win integer
--- @param count integer
function M.line_end(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
end

--- @param win integer
--- @param count integer
function M.non_blank_line_start(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
end

--- @param win integer
--- @param count integer
function M.non_blank_line_end(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
end

return M
