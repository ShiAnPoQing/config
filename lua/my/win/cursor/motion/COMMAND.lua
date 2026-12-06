--- @class my.win.cursor.motion.COMMAND
local M = {}
local fn = vim.fn

--- @return string, integer
local function get_cmdline_and_cmdpos()
  local cmd = fn.getcmdline()
  local pos = fn.getcmdpos()
  return cmd, pos
end

function M.line_start()
  local cmdline = get_cmdline_and_cmdpos()
  fn.setcmdline(cmdline, 1)
end

function M.line_end()
  local cmdline = get_cmdline_and_cmdpos()
  fn.setcmdline(cmdline, #cmdline + 1)
end

function M.non_blank_line_start()
  local cmdline, pos = get_cmdline_and_cmdpos()
  local _, new_pos = cmdline:find("^%s*[^%s]")
  if not new_pos or new_pos == pos then
    pos = 1
  else
    pos = new_pos
  end
  fn.setcmdline(cmdline, pos)
end

function M.non_blank_line_end()
  local cmdline, pos = get_cmdline_and_cmdpos()
  local new_pos = cmdline:find("[^%s]%s*$")
  if not new_pos or new_pos + 1 == pos then
    pos = #cmdline + 1
  else
    pos = new_pos + 1
  end
  fn.setcmdline(cmdline, pos)
end

local patterns = {
  word = [[\(\%(\%(\k\)\@!\S\)\+\)\|\(\k\+\)]],
  WORD = [[\S\+]],
}

local function backward_word_start(name, count)
  local cmdline, cmdpos = get_cmdline_and_cmdpos()
  local match = my.search_str_from(cmdline, patterns[name], cmdpos - 1, { count = -1, strict = false })[1]
  if not match then
    cmdpos = 1
  else
    cmdpos = match.start + 1
  end
  fn.setcmdline(cmdline, cmdpos)
end

local function forward_word_end(name, count)
  local cmdline, cmdpos = get_cmdline_and_cmdpos()
  local match = my.search_str_from(cmdline, patterns[name], cmdpos - 1, { count = 1, strict = false })[1]
  if not match then
    cmdpos = #cmdline + 1
  else
    cmdpos = match.end_ + 1
  end
  fn.setcmdline(cmdline, cmdpos)
end

local function match_prev_word(str, pos, pattern)
  local match = my.search_str_from(str, pattern, pos, { count = -1 })[1]
  if match and match.end_ == pos then
    match = my.search_str_from(str, pattern, match.start, { count = -1 })[1]
  end
  return match
end

local function backward_word_end(name, count)
  local cmdline, cmdpos = get_cmdline_and_cmdpos()
  local match = match_prev_word(cmdline, cmdpos - 1, patterns[name])
  if not match then
    cmdpos = 1
  else
    cmdpos = match.end_ + 1
  end
  fn.setcmdline(cmdline, cmdpos)
end

local function forward_word_start(name, count)
  local cmdline, cmdpos = get_cmdline_and_cmdpos()
  local match = my.search_str_from(cmdline, patterns[name], cmdpos - 1, { count = 1 })[1]
  if match and match.start == cmdpos - 1 then
    match = my.search_str_from(cmdline, patterns[name], match.end_, { count = 1 })[1]
  end
  if not match then
    cmdpos = #cmdline + 1
  else
    cmdpos = match.start + 1
  end
  fn.setcmdline(cmdline, cmdpos)
end

--- @param count integer
function M.word_start(count)
  if count > 0 then
    forward_word_start("word", count)
  else
    backward_word_start("word", count)
  end
end

--- @param count integer
function M.WORD_start(count)
  if count > 0 then
    forward_word_start("WORD", count)
  else
    backward_word_start("WORD", count)
  end
end

--- @param count integer
function M.word_end(count)
  if count > 0 then
    forward_word_end("word", count)
  else
    backward_word_end("word", count)
  end
end

--- @param count integer
function M.WORD_end(count)
  if count > 0 then
    forward_word_end("WORD", count)
  else
    backward_word_end("WORD", count)
  end
end

return M
