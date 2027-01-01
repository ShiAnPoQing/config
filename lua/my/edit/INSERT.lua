--- @class my.edit.INSERT
local M = {}

do
  --- @param cWORD boolean|nil
  --- @param backward boolean|nil
  local function delete_cword(cWORD, backward)
    local pattern = cWORD and [[\(\s\+\)\|\(\S\+\)]] or [[\(\%(\%(\k\)\@!\S\)\+\)\|\(\k\+\)\|\(\s\+\)]]
    local cursor = vim.api.nvim_win_get_cursor(0)
    local cword_match = my.buf.search(pattern, cursor, {
      strict = false,
      backward = backward,
      limit = 1,
      kind = "byte",
    })[1]
    if not cword_match then
      return
    end
    local lnum = cword_match.start_row
    if lnum > cursor[1] then
      local start = cursor[1] - 1
      local end_ = lnum
      local lines = vim.api.nvim_buf_get_lines(0, start, end_, true)
      local new_line = lines[1] .. lines[2]:sub(1, cword_match.start_col) .. lines[2]:sub(cword_match.end_col + 1)
      vim.api.nvim_buf_set_lines(0, start, end_, true, { new_line })
      vim.api.nvim_win_set_cursor(0, { cursor[1], cword_match.start_col + #lines[1] })
    else
      local start = lnum - 1
      local end_ = cursor[1]
      local lines = vim.api.nvim_buf_get_lines(0, start, end_, true)
      local new_line = lines[1]:sub(1, cword_match.start_col)
        .. lines[1]:sub(cword_match.end_col + 1)
        .. (lines[2] or "")
      vim.api.nvim_buf_set_lines(0, start, end_, true, { new_line })
      vim.api.nvim_win_set_cursor(0, { lnum, cword_match.start_col })
    end
  end

  --- @param backward boolean?
  function M.delete_cword(backward)
    delete_cword(false, backward)
  end

  --- @param backward boolean?
  function M.delete_cWORD(backward)
    delete_cword(true, backward)
  end
end

do
  local patterns = {
    word = {
      pattern = [[\(\%(\%(\k\)\@!\S\)\+\)\|\(\k\+\)]],
    },
    WORD = {
      pattern = [[\S\+]],
    },
  }

  local function match_next_word(cursor, pattern)
    local match = my.buf.search(pattern, cursor, { limit = 1 })[1]
    if match and match.start_col == cursor[2] then
      match = my.buf.search(pattern, { match.start_row, match.end_col }, { limit = 1 })[1]
    end
    return match
  end

  local function delete_to_forward_word_start(name)
    local cursor = vim.api.nvim_win_get_cursor(0)
    local match = match_next_word(cursor, patterns[name].pattern)
    if not match then
      local line = vim.api.nvim_get_current_line()
      vim.api.nvim_set_current_line(line:sub(1, cursor[2]))
      return
    end
    if match.start_row == cursor[1] then
      local line = vim.api.nvim_get_current_line()
      vim.api.nvim_set_current_line(line:sub(1, cursor[2]) .. line:sub(match.start_col + 1))
    else
      local start = cursor[1] - 1
      local end_ = match.end_row
      local lines = vim.api.nvim_buf_get_lines(0, start, end_, true)
      local new_line = lines[1]:sub(1, cursor[2]) .. lines[2]:sub(match.start_col + 1)
      vim.api.nvim_buf_set_lines(0, start, end_, true, { new_line })
    end
  end

  local function match_prev_word(cursor, pattern)
    local match = my.buf.search(pattern, cursor, {
      limit = 1,
      backward = true,
    })[1]
    if match and match.end_col == cursor[2] then
      match = my.buf.search(pattern, { match.start_row, match.start_col }, {
        limit = 1,
        backward = true,
      })[1]
    end
    return match
  end

  local function delete_to_backward_word_end(name)
    local cursor = vim.api.nvim_win_get_cursor(0)
    local match = match_prev_word(cursor, patterns[name].pattern)
    if not match then
      local line = vim.api.nvim_get_current_line()
      vim.api.nvim_set_current_line(line:sub(cursor[2] + 1))
      vim.api.nvim_win_set_cursor(0, { cursor[1], 0 })
      return
    end
    if match.start_row == cursor[1] then
      local line = vim.api.nvim_get_current_line()
      vim.api.nvim_set_current_line(line:sub(1, match.end_col) .. line:sub(cursor[2] + 1))
      vim.api.nvim_win_set_cursor(0, { match.start_row, match.end_col })
    else
      local start = match.start_row - 1
      local end_ = cursor[1]
      local lines = vim.api.nvim_buf_get_lines(0, start, end_, true)
      local new_line = lines[1]:sub(1, match.end_col + 1) .. lines[2]:sub(cursor[2] + 1)
      vim.api.nvim_buf_set_lines(0, start, end_, true, { new_line })
      vim.api.nvim_win_set_cursor(0, { match.start_row, match.end_col })
    end
  end

  local function delete_to_forward_word_end(name)
    local win = vim.api.nvim_get_current_win()
    local cursor = vim.api.nvim_win_get_cursor(win)
    local match_word
    if name == "word" then
      match_word = my.win.cursor.search_word
    elseif name == "WORD" then
      match_word = my.win.cursor.search_WORD
    end
    local match = match_word(win, {
      limit = 1,
      strict = false,
      kind = "byte",
    })[1]
    if not match then
      local line = vim.api.nvim_get_current_line()
      vim.api.nvim_set_current_line(line:sub(1, cursor[2]))
      return
    end
    if match.start_row == cursor[1] then
      local line = vim.api.nvim_get_current_line()
      vim.api.nvim_set_current_line(line:sub(1, cursor[2]) .. line:sub(match.end_col + 1))
    else
      local start = cursor[1] - 1
      local end_ = match.end_row
      local lines = vim.api.nvim_buf_get_lines(0, start, end_, true)
      local new_line = lines[1]:sub(1, cursor[2]) .. lines[2]:sub(match.end_col + 1)
      vim.api.nvim_buf_set_lines(0, start, end_, true, { new_line })
    end
  end

  local function delete_to_backward_word_start(name)
    local win = vim.api.nvim_get_current_win()
    local cursor = vim.api.nvim_win_get_cursor(win)
    local match_word
    if name == "word" then
      match_word = my.win.cursor.search_word
    else
      match_word = my.win.cursor.search_WORD
    end
    local match = match_word(win, {
      backward = true,
      limit = 1,
      strict = false,
      kind = "byte",
    })[1]
    if not match then
      local line = vim.api.nvim_get_current_line()
      vim.api.nvim_set_current_line(line:sub(cursor[2] + 1))
      vim.api.nvim_win_set_cursor(0, { cursor[1], 0 })
      return
    end
    if match.start_row == cursor[1] then
      local line = vim.api.nvim_get_current_line()
      vim.api.nvim_set_current_line(line:sub(1, match.start_col) .. line:sub(cursor[2] + 1))
      vim.api.nvim_win_set_cursor(0, { match.start_row, match.start_col })
    else
      local start = match.start_row - 1
      local end_ = cursor[1]
      local lines = vim.api.nvim_buf_get_lines(0, start, end_, true)
      local new_line = lines[1]:sub(1, match.start_col) .. lines[2]:sub(cursor[2] + 1)
      vim.api.nvim_buf_set_lines(0, start, end_, true, { new_line })
      vim.api.nvim_win_set_cursor(0, { match.start_row, match.start_col })
    end
  end

  function M.delete_to_backward_word_start()
    delete_to_backward_word_start("word")
  end

  function M.delete_to_backward_WORD_start()
    delete_to_backward_word_start("WORD")
  end

  function M.delete_to_backward_word_end()
    delete_to_backward_word_end("word")
  end

  function M.delete_to_backward_WORD_end()
    delete_to_backward_word_end("WORD")
  end

  function M.delete_to_forward_word_start()
    delete_to_forward_word_start("word")
  end

  function M.delete_to_forward_WORD_start()
    delete_to_forward_word_start("WORD")
  end

  function M.delete_to_forward_word_end()
    delete_to_forward_word_end("word")
  end

  function M.delete_to_forward_WORD_end()
    delete_to_forward_word_end("WORD")
  end
end

--- @param count integer
function M.delete_to_line_end(count)
  vim.validate("count", count, "number")
  count = math.abs(math.floor(count))
end

--- @param count integer
function M.delete_to_line_start(count) end

do
  local word_pattern = [[\(\%(\%(\k\)\@!\S\)\+\)\|\(\k\+\)]]
  local WORD_pattern = [[\S\+]]

  local function yank_to_pattern_pos(pattern, offset, cursor, count, regname)
    local pos = my.buf.search_position(pattern, cursor, {
      strict = false,
      kind = "byte",
      backward = count < 0,
      limit = math.abs(count),
      offset = offset,
    })
    if not pos then
      return
    end
    local start_row, start_col, end_row, end_col
    if count < 0 then
      start_row = pos[1]
      start_col = pos[2]
      end_row = cursor[1]
      end_col = cursor[2]
    else
      start_row = cursor[1]
      start_col = cursor[2]
      end_row = pos[1]
      end_col = pos[2]
    end
    local ns = vim.api.nvim_create_namespace("my.edit.yank")
    vim.hl.range(0, ns, "IncSearch", { start_row - 1, start_col }, { end_row - 1, end_col }, { timeout = 100 })
    local texts = vim.api.nvim_buf_get_text(0, start_row - 1, start_col, end_row - 1, end_col)
    vim.fn.setreg(regname, vim.fn.join(texts, ""))
  end

  local get_pattern_end = function(result)
    return vim.fn.strcharlen(result.text)
  end

  local get_pattern_start = function()
    return 0
  end

  local function hl_yank(start_row, start_col, end_row, end_col)
    local ns = vim.api.nvim_create_namespace("my.edit.yank")
    vim.hl.range(0, ns, "IncSearch", { start_row, start_col }, { end_row - 1, end_col }, { timeout = 100 })
  end

  --- @param count number
  local function normalize_nonzero_count(count)
    local raw_count = count
    count = count >= 0 and math.floor(count) or math.ceil(count)
    if count == 0 then
      error(string.format("count must be a non-zero integer, got %s (rounds to 0)", vim.inspect(raw_count)), 2)
    end
    return count
  end

  --- @param count integer
  --- @param regname? string
  function M.yank_to_word_start(count, regname)
    vim.validate("count", count, "number")
    vim.validate("regname", regname, "string", true)
    count = normalize_nonzero_count(count)
    regname = regname or my.util.get_yank_default_regname()
    local win = vim.api.nvim_get_current_win()
    my.win.cursor.each(win, function(cursor)
      yank_to_pattern_pos(word_pattern, get_pattern_start, cursor, count, regname)
    end)
  end

  --- @param count integer
  --- @param regname? string
  function M.yank_to_WORD_start(count, regname)
    vim.validate("count", count, "number")
    vim.validate("regname", regname, "string", true)
    count = normalize_nonzero_count(count)
    regname = regname or my.util.get_yank_default_regname()
    local win = vim.api.nvim_get_current_win()
    my.win.cursor.each(win, function(cursor)
      yank_to_pattern_pos(WORD_pattern, get_pattern_start, cursor, count, regname)
    end)
  end

  --- @param count integer
  --- @param regname? string
  function M.yank_to_word_end(count, regname)
    vim.validate("regname", regname, "string", true)
    vim.validate("count", count, "number")
    count = normalize_nonzero_count(count)
    regname = regname or my.util.get_yank_default_regname()
    my.win[0].cursor.each(function(cursor)
      yank_to_pattern_pos(word_pattern, get_pattern_end, cursor, count, regname)
    end)
  end

  --- @param count integer
  --- @param regname? string
  function M.yank_to_WORD_end(count, regname)
    vim.validate("count", count, "number")
    vim.validate("regname", regname, "string", true)
    count = normalize_nonzero_count(count)
    regname = regname or my.util.get_yank_default_regname()
    local win = vim.api.nvim_get_current_win()
    my.win.cursor.each(win, function(cursor)
      yank_to_pattern_pos(WORD_pattern, get_pattern_end, cursor, count, regname)
    end)
  end

  --- @param regname? string
  function M.yank_cword(regname)
    vim.validate("regname", regname, "string", true)
    regname = regname or my.util.get_yank_default_regname()
    local cursor = vim.api.nvim_win_get_cursor(0)
    local results = my.buf.search([[\(\%(\%(\k\)\@!\S\)\+\)\|\(\k\+\)\|\(\s\+\)]], cursor, {
      strict = false,
      finish = cursor,
      kind = "byte",
    })
    if #results == 0 then
      return
    end
    local result = results[#results]
    vim.fn.setreg(regname, result.text)
    local ns = vim.api.nvim_create_namespace("my.edit.yank")
    vim.hl.range(
      0,
      ns,
      "IncSearch",
      { result.start_row - 1, result.start_col },
      { result.end_row - 1, result.end_col },
      { timeout = 100 }
    )
  end

  --- @param regname? string
  function M.yank_cWORD(regname)
    vim.validate("regname", regname, "string", true)
    regname = regname or my.util.get_yank_default_regname()
  end

  --- @param count integer
  --- @param regname? string
  function M.yank_line(count, regname)
    vim.validate("count", count, "number")
    vim.validate("regname", regname, "string", true)
    count = math.floor(count)
    regname = regname or my.util.get_yank_default_regname()
    local buf = vim.api.nvim_get_current_buf()
    local cursor = vim.api.nvim_win_get_cursor(0)
    local start_row, end_row
    if count <= 0 then
      end_row = cursor[1]
      start_row = math.max(end_row + count, 1)
    else
      start_row = cursor[1]
      end_row = math.min(start_row + count, vim.api.nvim_buf_line_count(buf))
    end
    local lines = vim.api.nvim_buf_get_lines(buf, start_row - 1, end_row, false)
    local text = vim.fn.join(lines, "\n")
    if text == "" then
      return
    end
    text = text .. "\n"
    vim.fn.setreg(regname, text)
    local ns = vim.api.nvim_create_namespace("my.edit.yank")
    vim.hl.range(0, ns, "IncSearch", { start_row - 1, 0 }, { end_row - 1, 0 }, { timeout = 100, regtype = "V" })
  end

  --- @param count integer
  --- @param regname? string
  function M.yank_to_line_start(count, regname)
    vim.validate("count", count, "number")
    vim.validate("regname", regname, "string", true)
    if count < 0 then
      error("count must be >= 0, but got " .. count, 2)
    end
    count = math.floor(count)
    regname = regname or my.util.get_yank_default_regname()
    local buf = vim.api.nvim_get_current_buf()
    local cursor = vim.api.nvim_win_get_cursor(0)
    local lnum = cursor[1]
    local start_row = math.max(lnum - count - 1, 0)
    local start_col = 0
    local end_row = lnum
    local end_col = cursor[2]
    local lines = vim.api.nvim_buf_get_lines(buf, start_row, end_row, false)
    lines[1] = lines[1]:sub(start_col + 1)
    lines[#lines] = lines[#lines]:sub(1, end_col)
    local text = vim.fn.join(lines, "\n")
    if text == "" then
      return
    end
    vim.fn.setreg(regname, text)
    hl_yank(start_row, start_col, end_row, end_col)
  end

  --- @param count integer >= 0
  --- @param regname? string
  function M.yank_to_line_end(count, regname)
    vim.validate("count", count, "number")
    vim.validate("regname", regname, "string", true)
    if count < 0 then
      error("count must be >= 0, but got " .. count, 2)
    end
    count = math.floor(count)
    regname = regname or my.util.get_yank_default_regname()
    local buf = vim.api.nvim_get_current_buf()
    local cursor = vim.api.nvim_win_get_cursor(0)
    local lnum = cursor[1]
    local buf_line_count = vim.api.nvim_buf_line_count(buf)
    local start_row = lnum - 1
    local start_col = cursor[2]
    local end_row = math.min(lnum + count, buf_line_count)
    local lines = vim.api.nvim_buf_get_lines(buf, start_row, end_row, false)
    local end_col = #lines[#lines]
    lines[1] = lines[1]:sub(start_col + 1)
    lines[#lines] = lines[#lines]:sub(1, end_col)
    local text = vim.fn.join(lines, "\n")
    if text == "" then
      return
    end
    vim.fn.setreg(regname, text)
    hl_yank(start_row, start_col, end_row, end_col)
  end

  --- @param count integer
  --- @param regname? string
  function M.yank_to_non_blank_line_start(count, regname)
    vim.validate("count", count, "number")
    vim.validate("regname", regname, "string", true)
    count = math.abs(math.floor(count))
    regname = regname or my.util.get_yank_default_regname()
    local buf = vim.api.nvim_get_current_buf()
    local cursor = vim.api.nvim_win_get_cursor(0)
    local lnum = cursor[1]
    local start_row = math.max(lnum - count - 1, 0)
    local end_row = lnum
    local lines = vim.api.nvim_buf_get_lines(buf, start_row, end_row, false)
    local first_line = lines[1]
    local start_col = first_line:find("%S") or 1
    start_col = start_col - 1
    local end_col = cursor[2]
    if #lines == 1 then
      if start_col < cursor[2] then
        lines[1] = first_line:sub(start_col + 1, cursor[2])
      else
        lines[1] = first_line:sub(cursor[2] + 1, start_col)
      end
    else
      lines[1] = first_line:sub(start_col + 1)
      lines[#lines] = lines[#lines]:sub(1, end_col)
    end
    local text = vim.fn.join(lines, "\n")
    if text == "" then
      return
    end
    vim.fn.setreg(regname, text)
    hl_yank(start_row, start_col, end_row, end_col)
  end

  --- @param count integer
  --- @param regname? string
  function M.yank_to_non_blank_line_end(count, regname)
    vim.validate("count", count, "number")
    vim.validate("regname", regname, "string", true)
    count = math.abs(math.floor(count))
    regname = regname or my.util.get_yank_default_regname()
    local buf = vim.api.nvim_get_current_buf()
    local cursor = vim.api.nvim_win_get_cursor(0)
    local lnum = cursor[1]
    local buf_line_count = vim.api.nvim_buf_line_count(buf)
    local start_row = lnum - 1
    local start_col = cursor[2]
    local end_row = math.min(lnum + count, buf_line_count)
    local lines = vim.api.nvim_buf_get_lines(buf, start_row, end_row, false)
    local last_line = lines[#lines]
    local end_col = last_line:find("(%S)%s*$") or math.max(1, #last_line)
    end_col = end_col - 1
    if #lines == 1 then
      if end_col > cursor[2] then
        lines[1] = lines[1]:sub(start_col + 1, end_col + 1)
      else
        lines[1] = lines[1]:sub(end_col + 1 + 1, start_col + 1)
      end
    else
      lines[1] = lines[1]:sub(start_col + 1)
      lines[#lines] = lines[#lines]:sub(1, end_col)
    end
    local text = vim.fn.join(lines, "\n")
    if text == "" then
      return
    end
    vim.fn.setreg(regname, text)
    hl_yank(start_row, start_col, end_row, end_col + 1)
  end
end

--- @param count integer
function M.move_line(count)
  my.edit.NORMAL.move_line(count)
end

return M
