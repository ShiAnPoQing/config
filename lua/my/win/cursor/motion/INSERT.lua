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
--- @class my.win.cursor.motion.INSERT
--- @field word_start fun(count: integer, opts?: my.win.cursor.motion.WordMotion.Opts)
--- @field word_end fun(count: integer, opts?: my.win.cursor.motion.WordMotion.Opts)
--- @field WORD_start fun(count: integer, opts?: my.win.cursor.motion.WordMotion.Opts)
--- @field WORD_end fun(count: integer, opts?: my.win.cursor.motion.WordMotion.Opts)
local M = {}
local shared = my.win.cursor.motion._shared --[[@as my.win.cursor.motion._shared]]
local api = vim.api

M.word_end = shared.create_word_motion(function(result)
  return vim.fn.strcharlen(result.text)
end, "byte")
M.WORD_end = shared.create_word_motion(function(result)
  return vim.fn.strcharlen(result.text)
end, "byte", true)
M.word_start = shared.create_word_motion(function()
  return 0
end, "byte")
M.WORD_start = shared.create_word_motion(function()
  return 0
end, "byte", true)

--- @param line integer
--- @param max_line integer
--- @return integer
local function clamp_line(line, max_line)
  return math.max(0, math.min(max_line, line))
end

--- @param count integer
function M.line_end(count)
  vim.validate("count", count, "number")
  count = math.floor(count)
  local win = api.nvim_get_current_win()
  local buf = api.nvim_win_get_buf(win)
  local buf_line_count = api.nvim_buf_line_count(buf)
  my.win[win].cursor.update(function(cursor)
    local lnum = clamp_line(cursor[1] + count, buf_line_count)
    local line = api.nvim_buf_get_lines(buf, lnum - 1, lnum, false)[1]
    return { lnum, math.max(#line - 1, 0) }
  end, { mcursor = true })
end

--- @param count integer
function M.line_start(count)
  vim.validate("count", count, "number")
  vim.print("hao")
  my.win.cursor.motion.NORMAL.line_start(count)
end

--- @param buf integer
--- @param lnum integer
--- @param cursor [integer, integer]
--- @return [integer, integer]
local function compute_non_blank_line_end_pos(buf, lnum, cursor)
  local line = api.nvim_buf_get_lines(buf, lnum - 1, lnum, false)[1]
  local col = line:find("(%S)%s*$") or #line
  if col == cursor[2] and lnum == cursor[1] then
    col = #line
  end
  return { lnum, col }
end

--- @param count integer
function M.non_blank_line_end(count)
  vim.validate("count", count, "number")
  count = math.floor(count)
  local win = api.nvim_get_current_win()
  local buf = api.nvim_win_get_buf(win)
  local buf_line_count = api.nvim_buf_line_count(buf)
  my.win[win].cursor.update(function(cursor)
    return compute_non_blank_line_end_pos(buf, clamp_line(cursor[1] + count, buf_line_count), cursor)
  end, { mcursor = true })
end

--- @param count integer
function M.non_blank_line_start(count)
  vim.validate("count", count, "number")
  my.win.cursor.motion.NORMAL.non_blank_line_start(count)
end

return M
