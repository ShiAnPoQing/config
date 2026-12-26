--- @class my.edit.COMMAND
local M = {}

--- @return string, integer
local function get_cmdline_and_cmdpos()
  local cmd = vim.fn.getcmdline()
  local pos = vim.fn.getcmdpos()
  return cmd, pos
end

local patterns = {
  word = [[\(\%(\%(\k\)\@!\S\)\+\)\|\(\k\+\)]],
  WORD = [[\S\+]],
  _word = [[\(\%(\%(\k\)\@!\S\)\+\)\|\(\k\+\)\|\(\s\+\)]],
  _WORD = [[\(\s\+\)\|\(\S\+\)]],
}

do
  local function delete_cword(name, backward)
    vim.validate("backward", backward, "boolean", true)
    local cmdline, cmdpos = get_cmdline_and_cmdpos()
    local match =
      my.search_str(cmdline, patterns[name], cmdpos - 1, { count = backward and -1 or 1, strict = false })[1]
    if not match then
      return
    end
    vim.fn.setcmdline(cmdline:sub(1, match.start) .. cmdline:sub(match.end_ + 1), match.start + 1)
  end

  --- @param backward? boolean
  function M.delete_cword(backward)
    delete_cword("_word", backward)
  end

  --- @param backward? boolean
  function M.delete_cWORD(backward)
    delete_cword("_WORD", backward)
  end
end

do
  local function delete_to_forward_word_end(name)
    local cmdline, cmdpos = get_cmdline_and_cmdpos()
    local match = my.search_str(cmdline, patterns[name], cmdpos - 1, { count = 1, strict = false })[1]
    if not match then
      cmdline = cmdline:sub(1, cmdpos - 1)
    else
      cmdline = string.format("%s%s", cmdpos - 1 < 1 and "" or cmdline:sub(1, cmdpos - 1), cmdline:sub(match.end_ + 1))
    end
    vim.fn.setcmdline(cmdline, cmdpos)
  end

  local function delete_to_forward_word_start(name)
    local cmdline, cmdpos = get_cmdline_and_cmdpos()
    local match = my.search_str(cmdline, patterns[name], cmdpos - 1, { count = 1 })[1]
    if match and match.start == cmdpos - 1 then
      match = my.search_str(cmdline, patterns[name], match.end_, { count = 1 })[1]
    end
    if not match then
      cmdline = cmdline:sub(1, cmdpos - 1)
    else
      cmdline = string.format("%s%s", cmdpos - 1 < 1 and "" or cmdline:sub(1, cmdpos - 1), cmdline:sub(match.start + 1))
    end
    vim.fn.setcmdline(cmdline, cmdpos)
  end

  local function delete_to_backward_word_start(name)
    local cmdline, cmdpos = get_cmdline_and_cmdpos()
    local match = my.search_str(cmdline, patterns[name], cmdpos - 1, { count = -1, strict = false })[1]
    if not match then
      vim.fn.setcmdline(cmdline:sub(1, cmdpos - 1), 1)
      return
    end
    vim.fn.setcmdline(
      string.format("%s%s", match.start < 1 and "" or cmdline:sub(1, match.start), cmdline:sub(match.end_ + 1)),
      match.start + 1
    )
  end

  local function match_prev_word(str, pos, pattern)
    local match = my.search_str(str, pattern, pos, { count = -1 })[1]
    if match and match.end_ == pos then
      match = my.search_str(str, pattern, match.start, { count = -1 })[1]
    end
    return match
  end

  local function delete_to_backward_word_end(name)
    local cmdline, cmdpos = get_cmdline_and_cmdpos()
    local match = match_prev_word(cmdline, cmdpos - 1, patterns[name])
    if not match then
      vim.fn.setcmdline(cmdline:sub(cmdpos), 1)
      return
    end
    vim.fn.setcmdline(string.format("%s%s", cmdline:sub(1, match.end_), cmdline:sub(cmdpos)), match.end_ + 1)
  end

  function M.delete_to_forward_word_end()
    delete_to_forward_word_end("word")
  end

  function M.delete_to_forward_WORD_end()
    delete_to_forward_word_end("WORD")
  end

  function M.delete_to_forward_word_start()
    delete_to_forward_word_start("word")
  end

  function M.delete_to_forward_WORD_start()
    delete_to_forward_word_start("WORD")
  end

  function M.delete_to_backward_word_end()
    delete_to_backward_word_end("word")
  end

  function M.delete_to_backward_WORD_end()
    delete_to_backward_word_end("WORD")
  end

  function M.delete_to_backward_word_start()
    delete_to_backward_word_start("word")
  end

  function M.delete_to_backward_WORD_start()
    delete_to_backward_word_start("WORD")
  end
end

do
  function M.delete_to_non_blank_line_start()
    local cmd, pos = get_cmdline_and_cmdpos()
    if pos == 1 then
      return
    end
    local _, new_pos = cmd:find("^%s*[^%s]")
    if not new_pos or new_pos == pos then
      vim.fn.setcmdline(cmd:sub(pos), 1)
      return
    end
    local left_part = cmd:sub(1, new_pos - 1)
    vim.fn.setcmdline(left_part .. cmd:sub(pos), #left_part + 1)
  end

  function M.delete_to_non_blank_line_end()
    local cmd, pos = get_cmdline_and_cmdpos()
    if #cmd == pos - 1 then
      return
    end
    local new_pos = cmd:find("[^%s]%s*$")
    if not new_pos or new_pos == pos - 1 then
      vim.fn.setcmdline(cmd:sub(1, pos - 1), pos)
      return
    end
    vim.fn.setcmdline(cmd:sub(1, pos - 1) .. cmd:sub(new_pos + 1), pos)
  end

  function M.delete_to_line_start()
    local cmd, pos = get_cmdline_and_cmdpos()
    if pos == 1 then
      return
    end
    vim.fn.setcmdline(cmd:sub(pos), 1)
  end

  function M.delete_to_line_end()
    local cmd, pos = get_cmdline_and_cmdpos()
    if #cmd == pos - 1 then
      return
    end
    vim.fn.setcmdline(cmd:sub(1, pos - 1), pos)
  end
end

do
  --- @param count integer
  --- @param regname? string
  function M.yank_to_word_start(count, regname)
    vim.validate("count", count, "number")
    vim.validate("regname", regname, "string", true)
    regname = regname or my.util.get_yank_default_regname()
  end

  --- @param count integer
  --- @param regname? string
  function M.yank_to_word_end(count, regname)
    vim.validate("count", count, "number")
    vim.validate("regname", regname, "string", true)
    regname = regname or my.util.get_yank_default_regname()
  end

  --- @param count integer
  --- @param regname? string
  function M.yank_to_WORD_start(count, regname)
    vim.validate("count", count, "number")
    vim.validate("regname", regname, "string", true)
    regname = regname or my.util.get_yank_default_regname()
  end

  --- @param count integer
  --- @param regname? string
  function M.yank_to_WORD_end(count, regname)
    vim.validate("count", count, "number")
    vim.validate("regname", regname, "string", true)
    regname = regname or my.util.get_yank_default_regname()
  end

  --- @param regname? string
  function M.yank_cword(regname)
    vim.validate("regname", regname, "string", true)
    regname = regname or my.util.get_yank_default_regname()
  end

  --- @param regname? string
  function M.yank_cWORD(regname)
    vim.validate("regname", regname, "string", true)
    regname = regname or my.util.get_yank_default_regname()
  end

  --- @param regname? string
  function M.yank_to_line_end(regname)
    vim.validate("regname", regname, "string", true)
    regname = regname or my.util.get_yank_default_regname()
    local cmd, pos = get_cmdline_and_cmdpos()
    if pos == #cmd + 1 then
      return
    end
    local text = cmd:sub(pos - 1)
    vim.fn.setreg(regname, text)
  end

  --- @param regname? string
  function M.yank_to_line_start(regname)
    vim.validate("regname", regname, "string", true)
    regname = regname or my.util.get_yank_default_regname()
    local cmd, pos = get_cmdline_and_cmdpos()
    if pos == 1 then
      return
    end
    local text = cmd:sub(1, pos - 1)
    vim.fn.setreg(regname, text)
  end

  --- @param regname? string
  function M.yank_to_non_blank_line_end(regname)
    vim.validate("regname", regname, "string", true)
    regname = regname or my.util.get_yank_default_regname()
  end

  --- @param regname? string
  function M.yank_to_non_blank_line_start(regname)
    vim.validate("regname", regname, "string", true)
    regname = regname or my.util.get_yank_default_regname()
  end
end

return M
