--- @class my.edit.VISUAL
local M = {}

--- @param count integer
function M.move_line(count)
  vim.validate("count", count, "number")
  count = math.floor(count)
  if count == 0 then
    error("my.edit.VISUAL.move_line(): count cannot be 0", 2)
    return
  end
  local win = vim.api.nvim_get_current_win()
  local buf = vim.api.nvim_win_get_buf(win)
  local modifiable = vim.api.nvim_get_option_value("modifiable", { buf = buf })
  if not modifiable then
    return
  end
  vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "nx", false)
  local line_count = vim.api.nvim_buf_line_count(buf)
  local row, col = unpack(vim.api.nvim_win_get_cursor(win))
  local lines = vim.api.nvim_buf_get_lines(buf, row - 1, row, false)
  local start_row, start_col = unpack(vim.api.nvim_buf_get_mark(buf, "<"))
  local end_row, end_col = unpack(vim.api.nvim_buf_get_mark(buf, ">"))

  if count < 0 then
    count = math.max(-(start_row - 1), count)
    vim.api.nvim_buf_set_lines(buf, start_row - 1, end_row, false, {})
    vim.api.nvim_buf_set_lines(buf, start_row + count - 1, start_row + count - 1, false, lines)
  else
    count = math.min(line_count - end_row, count)
    vim.api.nvim_buf_set_lines(buf, end_row + count, end_row + count, false, lines)
    vim.api.nvim_buf_set_lines(buf, start_row - 1, end_row, false, {})
  end

  if row == start_row then
    vim.api.nvim_buf_set_mark(0, "<", end_row + count, end_col, {})
    vim.api.nvim_buf_set_mark(0, ">", start_row + count, start_col, {})
    vim.api.nvim_feedkeys("gv", "nx", false)
  else
    vim.api.nvim_buf_set_mark(0, "<", start_row + count, start_col, {})
    vim.api.nvim_buf_set_mark(0, ">", end_row + count, end_col, {})
    vim.api.nvim_feedkeys("gv", "nx", false)
  end
  vim.api.nvim_win_set_cursor(0, { row + count, col })
end

return M
