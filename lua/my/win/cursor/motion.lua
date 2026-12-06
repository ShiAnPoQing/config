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
})

local function get_mode_api(name)
  local mode = vim.api.nvim_get_mode().mode
  local submodule = M[mode]
  if submodule then
    return submodule[name]
  end
end

function M.line_end()
  local api = get_mode_api("line_end")
  if not api then
    return
  end
  api()
end

function M.non_blank_line_end()
  local api = get_mode_api("non_blank_line_end")
  if not api then
    return
  end
  api()
end

function M.line_start()
  local api = get_mode_api("line_start")
  if not api then
    return
  end
  api()
end

function M.non_blank_line_start()
  local api = get_mode_api("non_blank_line_start")
  if not api then
    return
  end
  api()
end

--- @param count integer
function M.word_start(count)
  vim.validate("count", count, "number")
  local api = get_mode_api("word_start")
  if not api then
    return
  end
  api(count)
end

--- @param count integer
function M.WORD_start(count)
  vim.validate("count", count, "number")
  local api = get_mode_api("WORD_start")
  if not api then
    return
  end
  api(count)
end

--- @param count integer
function M.word_end(count)
  vim.validate("count", count, "number")
  local api = get_mode_api("word_end")
  if not api then
    return
  end
  api(count)
end

--- @param count integer
function M.WORD_end(count)
  vim.validate("count", count, "number")
  local api = get_mode_api("WORD_end")
  if not api then
    return
  end
  api(count)
end

return M
