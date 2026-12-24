--- @class my.insert.VISUAL
local M = {}

--- @param count integer
function M.line_start(count)
  vim.validate("count", count, "number")
end

--- @param count integer
function M.line_end(count)
  vim.validate("count", count, "number")
end

--- @param count integer
function M.non_blank_line_start(count)
  vim.validate("count", count, "number")
end

--- @param count integer
function M.non_blank_line_end(count)
  vim.validate("count", count, "number")
end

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

return M
