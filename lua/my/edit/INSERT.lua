--- @class my.edit.INSERT
local M = {}

do
  --- @param cWORD boolean|nil
  --- @param backward boolean|nil
  local function delete_cword(cWORD, backward)
    local pattern = cWORD and [[\(\s\+\)\|\(\S\+\)]] or [[\(\%(\%(\k\)\@!\S\)\+\)\|\(\k\+\)\|\(\s\+\)]]
    local cursor = vim.api.nvim_win_get_cursor(0)
    local cword_match =
      my.buf.search(0, pattern, cursor, { count = backward and -1 or 1, strict = false, start_kind = "byte_offset" })[1]
    if not cword_match then
      return
    end
    local lnum = cword_match.row
    if lnum > cursor[1] then
      local start = cursor[1] - 1
      local end_ = lnum
      local lines = vim.api.nvim_buf_get_lines(0, start, end_, true)
      local new_line = lines[1] .. lines[2]:sub(1, cword_match.col) .. lines[2]:sub(cword_match.end_col + 1)
      vim.api.nvim_buf_set_lines(0, start, end_, true, { new_line })
      vim.api.nvim_win_set_cursor(0, { cursor[1], cword_match.col + #lines[1] })
    else
      local start = lnum - 1
      local end_ = cursor[1]
      local lines = vim.api.nvim_buf_get_lines(0, start, end_, true)
      local new_line = lines[1]:sub(1, cword_match.col) .. lines[1]:sub(cword_match.end_col + 1) .. (lines[2] or "")
      vim.api.nvim_buf_set_lines(0, start, end_, true, { new_line })
      vim.api.nvim_win_set_cursor(0, { lnum, cword_match.col })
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
    local match = my.buf.search(0, pattern, cursor, { start_kind = "byte_offset", count = 1 })[1]
    if match and match.col == cursor[2] then
      match = my.buf.search(0, pattern, { match.row, match.end_col }, { start_kind = "byte_offset", count = 1 })[1]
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
    if match.row == cursor[1] then
      local line = vim.api.nvim_get_current_line()
      vim.api.nvim_set_current_line(line:sub(1, cursor[2]) .. line:sub(match.col + 1))
    else
      local start = cursor[1] - 1
      local end_ = match.end_row
      local lines = vim.api.nvim_buf_get_lines(0, start, end_, true)
      local new_line = lines[1]:sub(1, cursor[2]) .. lines[2]:sub(match.col + 1)
      vim.api.nvim_buf_set_lines(0, start, end_, true, { new_line })
    end
  end

  local function match_prev_word(cursor, pattern)
    local match = my.buf.search(0, pattern, cursor, { start_kind = "byte_offset", count = -1 })[1]
    if match and match.end_col == cursor[2] then
      match = my.buf.search(0, pattern, { match.row, match.col }, { start_kind = "byte_offset", count = -1 })[1]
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
    if match.row == cursor[1] then
      local line = vim.api.nvim_get_current_line()
      vim.api.nvim_set_current_line(line:sub(1, match.end_col) .. line:sub(cursor[2] + 1))
      vim.api.nvim_win_set_cursor(0, { match.row, match.end_col })
    else
      local start = match.row - 1
      local end_ = cursor[1]
      local lines = vim.api.nvim_buf_get_lines(0, start, end_, true)
      local new_line = lines[1]:sub(1, match.end_col + 1) .. lines[2]:sub(cursor[2] + 1)
      vim.api.nvim_buf_set_lines(0, start, end_, true, { new_line })
      vim.api.nvim_win_set_cursor(0, { match.row, match.end_col })
    end
  end

  local function delete_to_forward_word_end(name)
    local cursor = vim.api.nvim_win_get_cursor(0)
    local match_word
    if name == "word" then
      match_word = my.win.cursor.search_word
    elseif name == "WORD" then
      match_word = my.win.cursor.search_WORD
    end
    local match = match_word(0, { count = 1, strict = false, start_kind = "byte_offset" })[1]
    if not match then
      local line = vim.api.nvim_get_current_line()
      vim.api.nvim_set_current_line(line:sub(1, cursor[2]))
      return
    end
    if match.row == cursor[1] then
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
    local cursor = vim.api.nvim_win_get_cursor(0)
    local match_word
    if name == "word" then
      match_word = my.win.cursor.search_word
    else
      match_word = my.win.cursor.search_WORD
    end
    local match = match_word(0, { count = -1, strict = false, start_kind = "byte_offset" })[1]
    if not match then
      local line = vim.api.nvim_get_current_line()
      vim.api.nvim_set_current_line(line:sub(cursor[2] + 1))
      vim.api.nvim_win_set_cursor(0, { cursor[1], 0 })
      return
    end
    if match.row == cursor[1] then
      local line = vim.api.nvim_get_current_line()
      vim.api.nvim_set_current_line(line:sub(1, match.col) .. line:sub(cursor[2] + 1))
      vim.api.nvim_win_set_cursor(0, { match.row, match.col })
    else
      local start = match.row - 1
      local end_ = cursor[1]
      local lines = vim.api.nvim_buf_get_lines(0, start, end_, true)
      local new_line = lines[1]:sub(1, match.col) .. lines[2]:sub(cursor[2] + 1)
      vim.api.nvim_buf_set_lines(0, start, end_, true, { new_line })
      vim.api.nvim_win_set_cursor(0, { match.row, match.col })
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

return M
