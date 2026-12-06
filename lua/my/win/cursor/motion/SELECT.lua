--- @class my.win.cursor.motion.SELECT
local M = {}

--- @param count integer
function M.word_start(count)
  vim.validate("count", count, "number")
end

--- @param count integer
function M.word_end(count)
  vim.validate("count", count, "number")
end

--- @param count integer
function M.WORD_start(count)
  vim.validate("count", count, "number")
end

--- @param count integer
function M.WORD_end(count)
  vim.validate("count", count, "number")
end

function M.line_start() end

function M.line_end() end

function M.non_blank_line_start() end

function M.non_blank_line_end() end

return M
