--- @class my._win.cursor.motion.SELECT
--- @field backward_word_start fun()
--- @field backward_word_end fun()
--- @field forward_word_start fun()
--- @field forward_word_end fun()
--- @field backward_WORD_start fun()
--- @field backward_WORD_end fun()
--- @field forward_WORD_start fun()
--- @field forward_WORD_end fun()
--- @field line_first_non_blank_character fun()
--- @field line_last_non_blank_character fun()
--- @field line_first_character fun()
--- @field line_last_character fun()

--- @class my.win.cursor.motion.SELECT
local M = {}

--- @param win integer
function M.backward_word_start(win)
  vim.validate("win", win, "number")
end

--- @param win integer
function M.backward_word_end(win)
  vim.validate("win", win, "number")
end

--- @param win integer
function M.forward_word_start(win)
  vim.validate("win", win, "number")
end

--- @param win integer
function M.forward_word_end(win)
  vim.validate("win", win, "number")
end

--- @param win integer
function M.backward_WORD_start(win)
  vim.validate("win", win, "number")
end

--- @param win integer
function M.backward_WORD_end(win)
  vim.validate("win", win, "number")
end

--- @param win integer
function M.forward_WORD_start(win)
  vim.validate("win", win, "number")
end

--- @param win integer
function M.forward_WORD_end(win)
  vim.validate("win", win, "number")
end

--- @param win integer
function M.line_first_character(win)
  vim.validate("win", win, "number")
end

--- @param win integer
function M.line_last_character(win)
  vim.validate("win", win, "number")
end

--- @param win integer
function M.line_first_non_blank_character(win)
  vim.validate("win", win, "number")
end

--- @param win integer
function M.line_last_non_blank_character(win)
  vim.validate("win", win, "number")
end

return M
