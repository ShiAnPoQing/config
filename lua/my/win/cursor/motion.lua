--[[
EXPECT:
  1. 同一 `motion` 在不同模式可以有不同的实现
    即同一 `motion` 可以在不同模式下有不同的特殊行为

  2. 同一 `motion` 在不同模式下执行都应产出一个相同的 `atom`
    即在某个模式下执行 `motion` 产出的 `atom`，应当可以用于在不同的模式下重放

    EXAMPLE：假如支持 `motion` 重放
          1. 在插入模式下执行一次 `motion`，产出的 `atom` 作为本次重放 `motion`
          2. 随后在任意模式下都应当可以重放本次 `motion`（这就需要保证 `atom` 一致性）

  3. `motion` 应当尊重 `multicursor`(see `lua/my/buf/mcursor.lua`)
      即使主光标并未移动，`multicursor` 也应当级联 `motion`(这在 neovim 是不支持的，但它有绝对理由理应支持)

  4. 无论是否存在 `multicursor`，`motion` 执行后产出的 `atom`，也应当尊重 `multicursor`
      即使本次 `motion` 执行时不存在 `multicursor`，其产出的 `atom`，应当可以用于在存在 `multicursor` 时进行重放

    EXAMPLE：假如支持 `motion` 重放
          1. 在非多光标编辑时执行一次 `motion`，产出的 `atom` 作为本次重放 `motion`
          2. 随后在多光标编辑时重放应当尊重 `multicursor`

  5. `motion` 应当支持 count

  6. `motion` 应当支持 `nvim_win_call`，用于对非当前窗口下的 cursor 执行 `motion`(远程)
--]]

--- @class my._win.cursor.motion
--- @field NORMAL my._win.cursor.motion.NORMAL
--- @field ["n"] my._win.cursor.motion.NORMAL
--- @field VISUAL my._win.cursor.motion.VISUAL
--- @field ["x"] my._win.cursor.motion.VISUAL
--- @field INSERT my._win.cursor.motion.INSERT
--- @field ["i"] my._win.cursor.motion.INSERT
--- @field COMMAND my.win.cursor.motion.COMMAND
--- @field ['c'] my.win.cursor.motion.COMMAND
--- @field SELECT my._win.cursor.motion.SELECT
--- @field ['s'] my._win.cursor.motion.SELECT
--- @field OPERATOR my._win.cursor.motion.OPERATOR
--- @field ['o'] my._win.cursor.motion.OPERATOR
--- @field word_start fun(count: integer, opts?: my.win.cursor.motion.word.Opts)
--- @field word_end fun(count: integer, opts?: my.win.cursor.motion.word.Opts)
--- @field WORD_start fun(count: integer, opts?: my.win.cursor.motion.word.Opts)
--- @field WORD_end fun(count: integer, opts?: my.win.cursor.motion.word.Opts)
--- @field non_blank_line_start fun(count: integer, opts?: my.win.cursor.motion.non_blank_line_start.Opts)
--- @field non_blank_line_end fun(count: integer, opts?: my.win.cursor.motion.non_blank_line_end.Opts)
--- @field line_start fun(count: integer, opts?: my.win.cursor.motion.line_start.Opts)
--- @field line_end fun(count: integer, opts?: my.win.cursor.motion.line_end.Opts)
--- @field paragraph_start fun(count: integer)
--- @field paragraph_end fun(count: integer)

--- @class my.win.cursor.motion
--- @field NORMAL my.win.cursor.motion.NORMAL
--- @field ["n"] my.win.cursor.motion.NORMAL
--- @field VISUAL my.win.cursor.motion.VISUAL
--- @field ["x"] my.win.cursor.motion.VISUAL
--- @field INSERT my.win.cursor.motion.INSERT
--- @field ["i"] my.win.cursor.motion.INSERT
--- @field COMMAND my.win.cursor.motion.COMMAND
--- @field ['c'] my.win.cursor.motion.COMMAND
--- @field SELECT my.win.cursor.motion.SELECT
--- @field ['s'] my.win.cursor.motion.SELECT
--- @field OPERATOR my.win.cursor.motion.OPERATOR
--- @field ['o'] my.win.cursor.motion.OPERATOR
local M = my.module.defer_require("my.win.cursor.motion", {
  ["NORMAL"] = {
    scope = true,
  },
  ["n"] = "NORMAL",
  ["VISUAL"] = {
    scope = true,
  },
  ["x"] = "VISUAL",
  ["INSERT"] = {
    scope = true,
  },
  ["i"] = "INSERT",
  ["SELECT"] = {
    scope = true,
  },
  ["s"] = "SELECT",
  ["COMMAND"] = true,
  ["c"] = "COMMAND",
  ["OPERATOR"] = {
    scope = true,
  },
  ["o"] = "OPERATOR",
  _shared = true,
  _context = true,
})

local redirect

--- @param name string
local function do_motion(name, ...)
  local mode = vim.api.nvim_get_mode().mode
  local submodule = M[mode]
  if not submodule then
    return
  end
  local motion = submodule[name]
  if motion then
    motion(...)
  else
    vim.notify(string.format('my.win.cursor.motion.%s: No such motion named "%s"', name, name), vim.log.levels.ERROR)
  end
end

--- @param mode string
--- @param name string
local function do_mode_motion(mode, name, ...)
  local submodule = M[mode]
  if not submodule then
    return
  end
  local motion = submodule[name]
  if motion then
    motion(...)
  else
    vim.notify(string.format('my.win.cursor.motion.%s: No such motion named "%s"', name, name), vim.log.levels.ERROR)
  end
end

--- @param win integer
--- @param count integer
--- @param opts? my.win.cursor.motion.line_end.Opts
function M.line_end(win, count, opts)
  return do_motion("line_end", win, count, opts)
end

--- @param win integer
--- @param count integer
--- @param opts? my.win.cursor.motion.non_blank_line_end.Opts
function M.non_blank_line_end(win, count, opts)
  return do_motion("non_blank_line_end", win, count, opts)
end

--- @param win integer
--- @param count integer
--- @param opts? my.win.cursor.motion.line_start.Opts
function M.line_start(win, count, opts)
  if redirect then
    redirect(win, count, opts)
    redirect = nil
    return
  end
  local mode = vim.api.nvim_get_mode().mode
  if mode == "i" then
    redirect = function(...)
      M.NORMAL._is_insert_mode_call_non_blank_line_end = true
      M.NORMAL.non_blank_line_start(...)
    end
    M.INSERT._feed_left_motion("line_start", win, count, opts)
    return
  end
  do_mode_motion(mode, "line_start", win, count, opts)
end

function M.feed(name, win, count, opts)
  vim.api.nvim_feedkeys(
    vim.keycode(
      string.format(
        "<cmd>lua my.win.cursor.motion.%s(%s, %s%s)<cr>",
        name,
        tostring(win),
        tostring(count),
        type(opts) == "table" and ", " .. vim.inspect(opts, { newline = " ", indent = "" }) or ""
      )
    ),
    "nt",
    false
  )
end

--- @param win integer
--- @param count integer
--- @param opts? my.win.cursor.motion.non_blank_line_start.Opts
function M.non_blank_line_start(win, count, opts)
  if redirect then
    redirect(win, count, opts)
    redirect = nil
    return
  end
  local mode = vim.api.nvim_get_mode().mode
  if mode == "i" then
    redirect = function(...)
      M.NORMAL._is_insert_mode_call_non_blank_line_end = true
      M.NORMAL.non_blank_line_start(...)
    end
    M.INSERT._feed_left_motion("non_blank_line_start", win, count, opts)
    return
  end
  do_mode_motion(mode, "non_blank_line_start", win, count, opts)
end

--- @class my.win.cursor.motion.word.Opts
--- @field wrap? boolean default true

--- @param win integer
--- @param count integer
--- @param opts? my.win.cursor.motion.word.Opts
function M.word_start(win, count, opts)
  return do_motion("word_start", win, count, opts)
end

--- @param win integer
--- @param count integer
--- @param opts? my.win.cursor.motion.word.Opts
function M.WORD_start(win, count, opts)
  return do_motion("WORD_start", win, count, opts)
end

--- @param win integer
--- @param count integer
--- @param opts? my.win.cursor.motion.word.Opts
function M.word_end(win, count, opts)
  return do_motion("word_end", win, count, opts)
end

--- @param win integer
--- @param count integer
--- @param opts? my.win.cursor.motion.word.Opts
function M.WORD_end(win, count, opts)
  return do_motion("WORD_end", win, count, opts)
end

--- @param win integer
--- @param count integer
function M.paragraph_start(win, count)
  return do_motion("paragraph_start", win, count)
end

--- @param win integer
--- @param count integer
function M.paragraph_end(win, count)
  return do_motion("paragraph_end", win, count)
end

return M
