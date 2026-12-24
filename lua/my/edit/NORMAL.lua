--- @class my.edit.NORMAL
local M = {}

--- @param count integer
function M.move_line(count)
  vim.validate("count", count, "number")
  count = math.floor(count)
  if count == 0 then
    error("my.edit.move_line(): count cannot be 0", 2)
    return
  end
  local buf = vim.api.nvim_get_current_buf()
  local modifiable = vim.api.nvim_get_option_value("modifiable", { buf = buf })
  if not modifiable then
    return
  end
  local win = vim.api.nvim_get_current_win()
  local line_count = vim.api.nvim_buf_line_count(buf)
  local row, col = unpack(vim.api.nvim_win_get_cursor(win))
  local lines = vim.api.nvim_buf_get_lines(buf, row - 1, row, false)

  if count < 0 then
    if row == 1 then
      return
    end
    count = math.max(-(row - 1), count)
    local new_row = row + count
    vim.api.nvim_buf_set_lines(buf, row - 1, row, false, {})
    vim.api.nvim_buf_set_lines(buf, new_row - 1, new_row - 1, false, lines)
    vim.api.nvim_win_set_cursor(win, { new_row, col })
  else
    if row == line_count then
      return
    end
    count = math.min(line_count - row, count)
    local new_row = row + count
    vim.api.nvim_buf_set_lines(buf, new_row, new_row, false, lines)
    vim.api.nvim_buf_set_lines(buf, row - 1, row, false, {})
    vim.api.nvim_win_set_cursor(win, { new_row, col })
  end
end

return M
