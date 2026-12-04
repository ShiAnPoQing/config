--[[
插入模式下的 motion 应当满足以下要求：
  ✓ 1. multicursor 应当级联: 保证 multicursor 就像 主光标 一样
       Solution:
         1. 退出 insert session，产出 insert atom
           ✓ feedkeys("esc", 'n')
         2. motion，产出 motion atom
           ✓ feedkeys(motion, 'nt')
         3. 重新进入 insert mode
           ✓ feedkeys(start_insert, 'n')

       这将无法满足 要求 3

  ✓ 2. 应当产生稳定的 atom：
         1. 保证 motion atom 可以被完整 replay
         2. 保证无论是否存在 multicursor，replay 都要保证 multicursor 级联

  ✗ 3. 应当在不退出插入模式下完成 motion: 防止不必要的光标闪烁
         这与 要求1 和 要求2 相悖:
           因为 start insert → stop insert 才算一个完整的 atom，
           导致无法将 motion atom 抽离
     ✓ 缓和: 只在未处于多光标，未处于 macro recording 完成 要求3
--]]

--- @class my._win.cursor.motion.INSERT
--- @field word_start fun(count: integer)
--- @field WORD_start fun(count: integer)
--- @field word_end fun(count: integer)
--- @field WORD_end fun(count: integer)

--- @class my.win.cursor.motion.INSERT
local M = {}

local patterns = {
  word = {
    search = function(buf, start, opts)
      return my.buf.search_word(buf, start, opts)
    end,
  },
  WORD = {
    search = function(buf, start, opts)
      return my.buf.search_WORD(buf, start, opts)
    end,
  },
}

--- @param buf integer
--- @param start [integer, integer]
--- @param pattern table
local function search_prev_word(buf, start, pattern)
  local match = pattern.search(buf, start, { start_kind = "boundary", count = -1 })[1]
  if match and match.end_col == start[2] then
    match = pattern.search(buf, { match.row, match.col }, { start_kind = "boundary", count = -1 })[1]
  end
  return match
end

--- @param buf integer
--- @param start [integer, integer]
--- @param pattern table
local function search_next_word(buf, start, pattern)
  local match = pattern.search(buf, start, { start_kind = "boundary", count = 1 })[1]
  if match and match.col == start[2] then
    match = pattern.search(buf, { match.row, match.end_col }, { start_kind = "boundary", count = 1 })[1]
  end
  return match
end

--- @param buf integer
--- @param start [integer, integer]
--- @param pattern table
--- @return [integer, integer]
local function compute_backward_word_end_pos(buf, start, pattern)
  local match = search_prev_word(buf, start, pattern)
  if not match then
    return { 1, 0 }
  end
  return { match.row, match.end_col }
end

--- @param buf integer
--- @param start [integer, integer]
--- @param pattern table
--- @return [integer, integer]
local function compute_forward_word_end_pos(buf, start, pattern)
  local match = pattern.search(buf, start, { count = 1, strict = false, start_kind = "boundary" })[1]
  if not match then
    local buf_line_count = vim.api.nvim_buf_line_count(buf)
    local line = vim.api.nvim_buf_get_lines(buf, buf_line_count - 1, buf_line_count, false)[1]
    return { buf_line_count, #line }
  end
  return { match.row, match.end_col }
end

--- @param buf integer
--- @param start [integer, integer]
--- @param pattern table
--- @return [integer, integer]
local function compute_forward_word_start_pos(buf, start, pattern)
  local match = search_next_word(buf, start, pattern)
  if not match then
    local buf_line_count = vim.api.nvim_buf_line_count(buf)
    local line = vim.api.nvim_buf_get_lines(buf, buf_line_count - 1, buf_line_count, false)[1]
    return { buf_line_count, #line }
  end
  return { match.row, match.col }
end

--- @param buf integer
--- @param start [integer, integer]
--- @param pattern table
--- @return [integer, integer]
local function compute_backward_word_start_pos(buf, start, pattern)
  local match = pattern.search(buf, start, { count = -1, strict = false, start_kind = "boundary" })[1]
  if not match then
    return { 1, 0 }
  end
  return { match.row, match.col }
end

--- @param win integer
--- @param buf integer
--- @param get_cursor fun(cursor: [integer, integer, integer]): [integer, integer]
local function update_cursors(win, buf, get_cursor)
  local main_cursor = vim.api.nvim_win_get_cursor(win)
  local cursors = my.multicursor.get(buf, 0, -1)
  my.multicursor.clear(buf, 0, -1)
  table.insert(cursors, 1, { -1, main_cursor[1] - 1, main_cursor[2] })
  for _, cursor in ipairs(cursors) do
    local pos = get_cursor(cursor)
    if cursor[1] == -1 then
      vim.api.nvim_win_set_cursor(win, pos)
    else
      vim.api.nvim_buf_set_extmark(buf, my.multicursor.ns, pos[1] - 1, pos[2], {})
    end
  end
end

--- @param win integer
--- @param count integer
--- @param pattern table
local function word_start(win, count, pattern)
  count = math.floor(count)
  if count == 0 then
    return
  end
  local buf = vim.api.nvim_win_get_buf(win)
  local compute_pos = count > 0 and compute_forward_word_start_pos or compute_backward_word_start_pos
  update_cursors(win, buf, function(cursor)
    return compute_pos(buf, { cursor[2] + 1, cursor[3] }, pattern)
  end)
end

--- @param win integer
--- @param count integer
--- @param pattern table
local function word_end(win, count, pattern)
  count = math.floor(count)
  if count == 0 then
    return
  end
  local buf = vim.api.nvim_win_get_buf(win)
  local compute_pos = count > 0 and compute_forward_word_end_pos or compute_backward_word_end_pos
  update_cursors(win, buf, function(cursor)
    return compute_pos(buf, { cursor[2] + 1, cursor[3] }, pattern)
  end)
end

--- @param win integer
--- @param count integer
function M.word_start(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  word_start(win, count, patterns["word"])
end

--- @param win integer
--- @param count integer
function M.WORD_start(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  word_start(win, count, patterns["WORD"])
end

--- @param win integer
--- @param count integer
function M.word_end(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  word_end(win, count, patterns["word"])
end

--- @param win integer
--- @param count integer
function M.WORD_end(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  word_end(win, count, patterns["WORD"])
end

return M
-- vim.api.nvim_create_autocmd("CmdAtom", {
--   callback = function(ev)
--     vim.print(ev.data)
--   end,
-- })
--  方案1: multicursor cascading
-- vim.keymap.set(
--   "n",
--   "<Plug>(my.win.cursor.motion.NORMAL.WORD_end)",
--   string.format("<Cmd>lua my.win.cursor.motion.NORMAL.WORD_end(%d, %d)<cr>", win, count)
-- )
-- vim.api.nvim_feedkeys(vim.keycode(string.format("<Plug>(my.win.cursor.motion.NORMAL.WORD_end)")), "mt", false)
-- if vim.fn.reg_recording() ~= "" then
--   vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "n", false)
--   vim.api.nvim_feedkeys(
--     vim.keycode(string.format("<Cmd>lua my.win.cursor.motion.NORMAL.WORD_end(%d, %d)<cr>", win, count)),
--     "nt",
--     false
--   )
--   vim.api.nvim_feedkeys("a", "n", false)
--   return
-- end
