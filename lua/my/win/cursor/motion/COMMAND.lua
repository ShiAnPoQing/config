--- @class my.win.cursor.motion.COMMAND
local M = {}

--- @return string, integer
local function get_cmdline_and_cmdpos()
  local cmd = vim.fn.getcmdline()
  local pos = vim.fn.getcmdpos()
  return cmd, pos
end

function M.line_first_character() end

function M.line_last_character() end

function M.line_first_non_blank_character()
  local cmdline, pos = get_cmdline_and_cmdpos()
  local _, new_pos = cmdline:find("^%s*[^%s]")
  if not new_pos or new_pos == pos then
    pos = 1
  else
    pos = new_pos
  end
  vim.fn.setcmdline(cmdline, pos)
end

function M.line_last_non_blank_character()
  local cmdline, pos = get_cmdline_and_cmdpos()
  local new_pos = cmdline:find("[^%s]%s*$")
  if not new_pos or new_pos + 1 == pos then
    pos = #cmdline + 1
  else
    pos = new_pos + 1
  end
  vim.fn.setcmdline(cmdline, pos)
end

local patterns = {
  word = [[\(\%(\%(\k\)\@!\S\)\+\)\|\(\k\+\)]],
  WORD = [[\S\+]],
}

local function backward_word_start(name)
  local cmdline, cmdpos = get_cmdline_and_cmdpos()
  local match = my.search_str_from(cmdline, patterns[name], cmdpos - 1, { count = -1, strict = false })[1]
  if not match then
    cmdpos = 1
  else
    cmdpos = match.start + 1
  end
  vim.fn.setcmdline(cmdline, cmdpos)
end

local function forward_word_end(name)
  local cmdline, cmdpos = get_cmdline_and_cmdpos()
  local match = my.search_str_from(cmdline, patterns[name], cmdpos - 1, { count = 1, strict = false })[1]
  if not match then
    cmdpos = #cmdline + 1
  else
    cmdpos = match.end_ + 1
  end
  vim.fn.setcmdline(cmdline, cmdpos)
end

function M.backward_word_start()
  backward_word_start("word")
end

function M.backward_WORD_start()
  backward_word_start("WORD")
end

local function match_prev_word(str, pos, pattern)
  local match = my.search_str_from(str, pattern, pos, { count = -1 })[1]
  if match and match.end_ == pos then
    match = my.search_str_from(str, pattern, match.start, { count = -1 })[1]
  end
  return match
end

local function backward_word_end(name)
  local cmdline, cmdpos = get_cmdline_and_cmdpos()
  local match = match_prev_word(cmdline, cmdpos - 1, patterns[name])
  if not match then
    cmdpos = 1
  else
    cmdpos = match.end_ + 1
  end
  vim.fn.setcmdline(cmdline, cmdpos)
end

function M.backward_word_end()
  backward_word_end("word")
end

function M.backward_WORD_end()
  backward_word_end("WORD")
end

local function forward_word_start(name)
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
  vim.fn.setcmdline(cmdline, cmdpos)
end

function M.forward_word_start()
  forward_word_start("word")
end

function M.forward_WORD_start()
  forward_word_start("WORD")
end

function M.forward_word_end()
  forward_word_end("word")
end

function M.forward_WORD_end()
  forward_word_end("WORD")
end

return M
