--- @class my.insert
local M = my.module.defer_require("my.insert", {
  NORMAL = true,
  ["n"] = "NORMAL",
  VISUAL = true,
  ["x"] = "VISUAL",
})

--- @param name string
local function do_mode_insert(name, ...)
  local mode = vim.api.nvim_get_mode().mode
  if vim.list_contains({ "v", "V", "" }, mode) then
    mode = "x"
  end
  if M[mode] then
    return my.util.try(M[mode][name], ...)
  end
end

--- @param count integer
function M.line_start(count)
  vim.validate("count", count, "number")
  do_mode_insert("line_start", count)
end

--- @param count integer
function M.line_end(count)
  vim.validate("count", count, "number")
  do_mode_insert("line_end", count)
end

--- @param count integer
function M.non_blank_line_start(count)
  vim.validate("count", count, "number")
  do_mode_insert("non_blank_line_start", count)
end

--- @param count integer
function M.non_blank_line_end(count)
  vim.validate("count", count, "number")
  do_mode_insert("non_blank_line_end", count)
end

--- @param count integer
function M.word_start(count)
  vim.validate("count", count, "number")
  do_mode_insert("word_start", count)
end

--- @param count integer
function M.word_end(count)
  vim.validate("count", count, "number")
  do_mode_insert("word_end", count)
end

--- @param count integer
function M.WORD_start(count)
  vim.validate("count", count, "number")
  do_mode_insert("WORD_start", count)
end

--- @param count integer
function M.WORD_end(count)
  vim.validate("count", count, "number")
  do_mode_insert("WORD_end", count)
end

return M
