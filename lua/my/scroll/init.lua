--- @class my.scroll
local M = {}

local function get_scroll_page_down_view()
  local wininfo = vim.fn.getwininfo(vim.api.nvim_get_current_win())[1]
  local endline = vim.fn.line("$")
  if endline == wininfo.botline then
    return
  end
  local line = vim.fn.line(".")
  local scroll_line_count = math.min(vim.v.count1 * wininfo.height, endline - line)
  local view = vim.fn.winsaveview()
  view.topline = view.topline + scroll_line_count
  view.lnum = view.lnum + scroll_line_count
  view.col = view.curswant
  return view
end

local function get_scroll_page_up_view()
  local wininfo = vim.fn.getwininfo(vim.api.nvim_get_current_win())[1]
  if wininfo.topline == 1 then
    return
  end
  local scroll_line_count = math.min(vim.v.count1 * wininfo.height, wininfo.topline - 1)
  local view = vim.fn.winsaveview()
  view.topline = view.topline - scroll_line_count
  view.lnum = view.lnum - scroll_line_count
  view.col = view.curswant
  return view
end

function M.page_down()
  local view = get_scroll_page_down_view()
  if not view then
    return
  end
  vim.fn.winrestview(view)
end

function M.page_up()
  local view = get_scroll_page_up_view()
  if not view then
    return
  end
  vim.fn.winrestview(view)
end

local function fix_insert_mode_view(view)
  local line = vim.fn.line(".")
  local move = "<up>"
  if line == 1 then
    move = "<down>"
  end
  vim.api.nvim_feedkeys(
    vim.keycode(string.format(move .. "<Cmd>lua vim.fn.winrestview(%s)<cr>", vim.inspect(view):gsub("\n", ""))),
    "n",
    false
  )
end

function M.i_scroll_page_down()
  local view = get_scroll_page_down_view()
  if not view then
    return
  end
  vim.fn.winrestview(view)
  fix_insert_mode_view(view)
end

function M.i_scroll_page_up()
  local view = get_scroll_page_up_view()
  if not view then
    return
  end
  vim.fn.winrestview(view)
  fix_insert_mode_view(view)
end

return M
