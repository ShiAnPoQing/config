--- @class my._win.cursor.motion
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
--- @field OPERATOR my._win.cursor.motion.OPERATOR
--- @field ['o'] my._win.cursor.motion.OPERATOR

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
  -- PatternMotion = true,
})

local function do_mode_motion(name, ...)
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

function M.line_end()
  return do_mode_motion("line_end")
end

function M.non_blank_line_end()
  return do_mode_motion("non_blank_line_end")
end

function M.line_start()
  return do_mode_motion("line_start")
end

function M.non_blank_line_start()
  return do_mode_motion("non_blank_line_start")
end

--- @class my.win.cursor.motion.WordMotion.Opts
--- @field wrap? boolean default true

--- @param count integer
--- @param opts? my.win.cursor.motion.WordMotion.Opts
function M.word_start(count, opts)
  return do_mode_motion("word_start", count, opts)
end

--- @param count integer
--- @param opts? my.win.cursor.motion.WordMotion.Opts
function M.WORD_start(count, opts)
  return do_mode_motion("WORD_start", count, opts)
end

--- @param count integer
--- @param opts? my.win.cursor.motion.WordMotion.Opts
function M.word_end(count, opts)
  return do_mode_motion("word_end", count, opts)
end

--- @param count integer
--- @param opts? my.win.cursor.motion.WordMotion.Opts
function M.WORD_end(count, opts)
  return do_mode_motion("WORD_end", count, opts)
end

return M
