--- @class my.env.pro.insert.NORMAL
--- @field TERMINAL my.env.pro.insert.NORMAL.TERMINAL
local M = my.util.defer_require(..., {
  TERMINAL = true,
  ["nt"] = "TERMINAL",
})

local function is_blank_line(buf, lnum)
  local line = vim.api.nvim_buf_get_lines(buf, lnum - 1, lnum, false)[1]
  return line:find("^%s*$") and true or nil
end

local function is_current_blank_line()
  return is_blank_line(0, vim.fn.line("."))
end

-- :h 0
function M.first()
  local mode = vim.api.nvim_get_mode().mode
  if M[mode] then
    M[mode].first()
    return
  end

  if is_current_blank_line() and not my.multicursor.active() then
    vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(vim.v.count1 .. "A<C-f>", true, false, true), "n", false)
  else
    vim.api.nvim_feedkeys("0" .. vim.v.count1 .. "i", "n", false)
    -- Fallback:
    -- [[
    -- First Atom: <Cmd>lua my.insert.NORMAL._reset_multicursor_to_line_first_character()<CR>
    -- vim.api.nvim_feedkeys(
    --   vim.keycode("<Cmd>lua my.insert.NORMAL._reset_multicursor_to_line_first_character()<CR>"),
    --   "nt",
    --   false
    -- )
    -- -- Second Atom: insert session
    -- vim.api.nvim_feedkeys(vim.v.count1 .. "i", "n", false)
    --]]
  end
end

function M._reset_multicursor_to_line_first_character()
  my.multicursor.transform(0, function(_, extmark)
    return { extmark[1], 0 }
  end)
  vim.api.nvim_win_set_cursor(0, { vim.fn.line("."), 0 })
end

function M._reset_multicursor_to_line_last_character()
  my.multicursor.transform(0, function(_, extmark)
    return { extmark[1], #vim.api.nvim_buf_get_lines(0, extmark[1], extmark[1] + 1, true)[1] }
  end)
  vim.api.nvim_win_set_cursor(0, { vim.fn.line("."), #vim.api.nvim_get_current_line() })
end

--- `my.insert.NORMAL.last()` is a function that provides atoms.
--- You cannot map `<Cmd>lua my.insert.NORMAL.last()<CR>`
--- You can map:
---  function()
---     my.insert.NORMAL.last()
---  end
function M.last()
  local mode = vim.api.nvim_get_mode().mode
  if M[mode] then
    M[mode].last()
    return
  end

  if is_current_blank_line() and not my.multicursor.active() then
    vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(vim.v.count1 .. "A<C-f>", true, false, true), "n", false)
    return
  end
  vim.api.nvim_feedkeys(vim.v.count1 .. "A", "n", false)
  -- Fallback:
  --[[
  -- First Atom: <Cmd>lua my.insert.NORMAL._reset_multicursor_to_line_last_character()<CR>
  --             Why not use `multicursor follow to move`?
  --             Because when primary cursor is at a blank line, multicursor will not follow it.
  --             So I use `reset multicursor`.
  vim.api.nvim_feedkeys(
    vim.keycode("<Cmd>lua my.insert.NORMAL._reset_multicursor_to_line_last_character()<CR>"),
    "nt",
    false
  )
  -- Second Atom: insert session
  vim.api.nvim_feedkeys(vim.v.count1 .. "a", "n", false)
  --]]
end

function M.first_non_blank()
  local mode = vim.api.nvim_get_mode().mode
  if M[mode] then
    M[mode].first_non_blank()
    return
  end

  if is_current_blank_line() and not my.multicursor.active() then
    vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(vim.v.count1 .. "I<C-f>", true, false, true), "n", false)
  else
    vim.api.nvim_feedkeys(vim.v.count1 .. "I", "n", false)
  end
end

local function get_prev_non_blank_line_indent()
  local lnum = vim.fn.line(".")
  local space = ""
  while lnum > 0 do
    local line = vim.api.nvim_buf_get_lines(0, lnum - 2, lnum - 1, false)[1]
    if not is_blank_line(0, lnum - 1) then
      local f = line:find("%S") - 1
      space = vim.fn["repeat"](" ", f)
      break
    end
    lnum = lnum - 1
  end
  return space
end

-- :h g_
function M.last_non_blank()
  local mode = vim.api.nvim_get_mode().mode
  if M[mode] then
    M[mode].last_non_blank()
    return
  end
  local has_multicursor = my.multicursor.active()

  if is_current_blank_line() and not has_multicursor then
    if vim.bo.cindent then
      vim.api.nvim_feedkeys(vim.keycode(vim.v.count1 .. "A<C-f>"), "n", false)
    else
      local indent = get_prev_non_blank_line_indent()
      local lnum = vim.fn.line(".")
      vim.api.nvim_buf_set_lines(0, lnum - 1, lnum, false, { indent })
      vim.api.nvim_feedkeys("A", "n", false)
    end
  else
    -- 尽可能减少光标闪烁问题
    if vim.v.count1 == 1 and not has_multicursor then
      vim.cmd.startinsert()
      local line = vim.api.nvim_get_current_line()
      local col = #line - line:reverse():find("%S") + 1
      vim.api.nvim_win_set_cursor(0, { vim.fn.line("."), col })
      return
    end
    vim.api.nvim_feedkeys("g_" .. vim.v.count1 .. "a", "n", false)
  end
end

return M
