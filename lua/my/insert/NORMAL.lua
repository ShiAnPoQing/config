--- @class my.insert.NORMAL
local M = {}

--- @class my.insert.NORMAL.LineInsert.Opts
--- @field auto_indent? boolean default true
--- @field count? integer

--- @param buf integer
--- @param lnum integer
--- @return boolean
local function is_blank_line(buf, lnum)
  local line = vim.api.nvim_buf_get_lines(buf, lnum - 1, lnum, false)[1]
  return line:find("^%s*$") and true or false
end

--- @return boolean
local function is_current_line_blank()
  return is_blank_line(0, vim.fn.line("."))
end

--- @return integer
function _G.prev_line_indent()
  local lnum = vim.fn.line(".") - 1
  local prev_indent = 0
  while lnum > 0 do
    prev_indent = vim.fn.indent(lnum)
    if not is_blank_line(0, lnum) then
      return prev_indent
    end
    lnum = lnum - 1
  end
  return prev_indent
end

local function insert_and_auto_indent_blank_line()
  if vim.bo.indentexpr ~= "" or vim.bo.cindent then
    vim.api.nvim_feedkeys(string.format("%dA%s", vim.v.count1, vim.keycode("<C-f>")), "n", false)
  else
    vim.bo.indentexpr = "v:lua.prev_line_indent()"
    vim.api.nvim_feedkeys(
      string.format("%dA%s", vim.v.count1, vim.keycode('<C-f><cmd>setl indentexpr=""<cr>')),
      "n",
      false
    )
  end
end

--- @param count integer
--- @param opts? my.insert.NORMAL.LineInsert.Opts
function M.line_start(count, opts)
  vim.validate("count", count, "number")
  vim.validate("opts", opts, "table", true)
  opts = opts or {}
  local auto_indent = opts.auto_indent ~= false
  my.win.cursor.motion.NORMAL.line_start(0, count, { mcursor = true, smart = false })
  if auto_indent and is_current_line_blank() then
    insert_and_auto_indent_blank_line()
  else
    vim.api.nvim_feedkeys("i", "n", false)
  end
end

--- @param count integer
--- @param opts? my.insert.NORMAL.LineInsert.Opts
function M.line_end(count, opts)
  vim.validate("count", count, "number")
  vim.validate("opts", opts, "table", true)
  opts = opts or {}
  local auto_indent = opts.auto_indent ~= false
  my.win.cursor.motion.NORMAL.line_end(0, count, { follow = true, smart = false })
  if auto_indent and is_current_line_blank() then
    insert_and_auto_indent_blank_line()
  else
    vim.api.nvim_feedkeys("a", "n", false)
  end
end

--- @param count integer
--- @param opts? my.insert.NORMAL.LineInsert.Opts
function M.non_blank_line_start(count, opts)
  vim.validate("count", count, "number")
  vim.validate("opts", opts, "table", true)
  opts = opts or {}
  local auto_indent = opts.auto_indent ~= false
  my.win.cursor.motion.NORMAL.non_blank_line_start(0, count, { follow = true, smart = false })
  if auto_indent and is_current_line_blank() then
    insert_and_auto_indent_blank_line()
  else
    vim.api.nvim_feedkeys("i", "n", false)
  end
end

--- @param opts? my.insert.NORMAL.LineInsert.Opts
--- @param count integer
function M.non_blank_line_end(count, opts)
  vim.validate("count", count, "number")
  vim.validate("opts", opts, "table", true)
  opts = opts or {}
  local auto_indent = opts.auto_indent ~= false
  my.win.cursor.motion.NORMAL.non_blank_line_end(0, count, { follow = true, smart = false })
  if auto_indent and is_current_line_blank() then
    insert_and_auto_indent_blank_line()
  else
    vim.api.nvim_feedkeys("a", "n", false)
  end
end

--- @param count integer
function M.word_start(count)
  vim.validate("count", count, "number")
end

--- @param count integer
function M.word_end(count)
  vim.validate("count", count, "number")
end

--- @param count integer
function M.WORD_start(count)
  vim.validate("count", count, "number")
end

--- @param count integer
function M.WORD_end(count)
  vim.validate("count", count, "number")
end

return M
