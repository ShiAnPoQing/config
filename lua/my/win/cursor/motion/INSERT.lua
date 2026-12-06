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

do
  --- @type my.win.cursor.motion.PatternMotion.Config[]
  local configs = {
    {
      name = "word",
      pattern = [[\(\%(\%(\k\)\@!\S\)\+\)\|\(\k\+\)]],
      cursor_kind = "byte_offset",
    },
    {
      name = "WORD",
      pattern = [[\S\+]],
      cursor_kind = "byte_offset",
    },
  }

  local PatternMotion = my.win.cursor.motion.PatternMotion --[[@as my.win.cursor.motion.PatternMotion]]
  for _, pattern in pairs(configs) do
    local motion = PatternMotion:new(pattern)
    motion:build(function(ctx)
      M[ctx.name] = ctx.motion
    end)
  end
end

--- @param count integer
function M.line_end(count)
  vim.validate("count", count, "number")
  my.win.cursor.motion.NORMAL.line_end(count)
end

--- @param count integer
function M.line_start(count)
  vim.validate("count", count, "number")
  my.win.cursor.motion.NORMAL.line_start(count)
end

--- @param count integer
function M.non_blank_line_start(count)
  vim.validate("count", count, "number")
  my.win.cursor.motion.NORMAL.non_blank_line_start(count)
end

--- @param count integer
function M.non_blank_line_end(count)
  vim.validate("count", count, "number")
  my.win.cursor.motion.NORMAL.non_blank_line_end(count)
end

return M
