--- @class my.buf.util
local M = {}

--- @param pos [integer, integer] (1, 0)-based
--- @return string
function M.char_at(pos)
  M.validate_pos(pos)
  local buf = vim.api.nvim_get_current_buf()
  local lnum = pos[1]
  return my.util.str_char_at(vim.api.nvim_buf_get_lines(buf, lnum - 1, lnum, false)[1], pos[2] + 1)
end

--- @param pos [integer, integer]
function M.validate_pos(pos)
  vim.validate("pos", pos, "table")
  local lnum = pos[1]
  local col = pos[2]
  if not (#pos == 2 and type(lnum) == "number" and type(col) == "number") then
    error("pos must be [integer, integer]", 2)
  end
  local buf = vim.api.nvim_get_current_buf()
  if lnum < 1 or lnum > vim.api.nvim_buf_line_count(buf) then
    error("Invalid 'row': out of range", 2)
  end

  if col < 0 or col > math.max(#vim.api.nvim_buf_get_lines(buf, lnum - 1, lnum, false)[1] - 1, 0) then
    error("Invalid 'col': out of range", 2)
  end
end

return M
