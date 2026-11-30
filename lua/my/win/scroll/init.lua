--- @class my._win.scroll
--- @field down fun(count)
--- @field up fun(count)
--- @field left fun(count)
--- @field right fun(count)
--- @field page_down fun(count)
--- @field page_upp fun(count)
--- @field half_page_down fun(count)
--- @field half_page_up fun(count)
--- @field half_page_right fun(count)
--- @field half_page_left fun(count)

--- @class my.win.scroll
local M = {}
local api = vim.api
local fn = vim.fn

--- @return boolean
local function is_none_virtualedit()
  ---@diagnostic disable-next-line: param-type-mismatch
  local virtualedit = vim.opt.virtualedit:get() --[[@as table<string>]]
  if #virtualedit == 0 then
    return true
  end
  for _, value in ipairs(virtualedit) do
    if value == "none" or value == "NONE" then
      return true
    end
  end
  return false
end

--- @param win integer
--- @param count integer
function M.down(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  count = math.floor(count)
  local key = count .. "<C-e>"
  api.nvim_win_call(win, function()
    if not my.wo.scroll_only then
      vim.cmd("normal! " .. vim.keycode(key))
      return
    end
    if fn.line(".") == fn.line("$") then
      return
    end
    vim.cmd("normal! " .. vim.keycode(key .. count .. "j"))
  end)
end

--- @param win integer
--- @param count integer
function M.up(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  count = math.floor(count)
  local key = count .. "<C-y>"
  api.nvim_win_call(win, function()
    if not my.wo.scroll_only then
      vim.cmd("normal! " .. vim.keycode(key))
      return
    end
    if fn.line("w0") == 1 then
      return
    end
    vim.cmd("normal! " .. vim.keycode(key .. count .. "k"))
  end)
end

--- @param win integer
--- @param count integer
function M.right(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  count = math.floor(count)
  local key = count .. "zh"
  api.nvim_win_call(win, function()
    local mode = api.nvim_get_mode().mode

    if not my.wo.scroll_only then
      if mode == "i" then
        local cursor = api.nvim_win_get_cursor(win)
        vim.cmd("normal! " .. key .. vim.keycode("<Ignore>"))
        api.nvim_win_set_cursor(win, cursor)
      else
        vim.cmd("normal! " .. key)
      end
      return
    end

    local wininfo = fn.getwininfo(api.nvim_get_current_win())[1]
    if wininfo.leftcol == 0 then
      return
    end
    vim.cmd("normal! " .. key .. count .. "h")
  end)
end

--- @param win integer
--- @param count integer
function M.left(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  count = math.floor(count)
  local key = count .. "zl"
  api.nvim_win_call(win, function()
    local mode = api.nvim_get_mode().mode
    if not my.wo.scroll_only then
      if mode == "i" then
        local cur = api.nvim_win_get_cursor(win)
        vim.cmd("normal! " .. key .. vim.keycode("<Ignore>"))
        api.nvim_win_set_cursor(win, cur)
      else
        vim.cmd("normal! " .. key)
      end
      return
    end
    key = key .. count .. "l"
    vim.cmd("normal! " .. key)
  end)
end

local function get_scroll_page_down_view(win, count)
  local wininfo = fn.getwininfo(win)[1]
  local endline = fn.line("$")
  if endline == wininfo.botline then
    return
  end
  local line = fn.line(".")
  local scroll_line_count = math.min(count * wininfo.height, endline - line)
  local view = fn.winsaveview()
  view.topline = view.topline + scroll_line_count
  view.lnum = view.lnum + scroll_line_count
  if is_none_virtualedit() then
    view.col = fn.virtcol2col(win, view.lnum, view.curswant + 1) - 1
  else
    local virtcol = fn.virtcol(".") --[[@as integer]]
    local col = fn.virtcol2col(win, view.lnum, virtcol)
    view.col = col - 1
    view.coladd = virtcol - fn.virtcol({ view.lnum, col })
  end
  return view
end

--- @param win integer
--- @param count integer
function M.page_down(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  count = math.floor(count)
  win = win == 0 and vim.api.nvim_get_current_win() or win
  api.nvim_win_call(win, function()
    local view = get_scroll_page_down_view(win, count)
    if not view then
      return
    end
    fn.winrestview(view)
  end)
end

local function get_scroll_page_up_view(win, count)
  local wininfo = fn.getwininfo(win)[1]
  if wininfo.topline == 1 then
    return
  end
  local scroll_line_count = math.min(count * wininfo.height, wininfo.topline - 1)
  local view = fn.winsaveview()
  view.topline = view.topline - scroll_line_count
  view.lnum = view.lnum - scroll_line_count
  if is_none_virtualedit() then
    view.col = fn.virtcol2col(win, view.lnum, view.curswant + 1) - 1
  else
    local virtcol = fn.virtcol(".") --[[@as integer]]
    local col = fn.virtcol2col(win, view.lnum, virtcol)
    view.col = col - 1
    view.coladd = virtcol - fn.virtcol({ view.lnum, col })
  end
  return view
end

--- @param win integer
--- @param count integer
function M.page_up(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  count = math.floor(count)
  win = win == 0 and api.nvim_get_current_win() or win
  api.nvim_win_call(win, function()
    local view = get_scroll_page_up_view(win, count)
    if not view then
      return
    end
    fn.winrestview(view)
  end)
end

local old_virtualedit

local function create_scroll_augroup()
  return vim.api.nvim_create_augroup("my.win.scroll", { clear = true })
end

local function set_virtualedit()
  local group = create_scroll_augroup()
  if not old_virtualedit then
    old_virtualedit = vim.o.virtualedit
  end
  if old_virtualedit == "all" then
    old_virtualedit = nil
    return
  end
  vim.o.virtualedit = "all"
  vim.api.nvim_create_autocmd("CursorMoved", {
    group = group,
    callback = function()
      if old_virtualedit == vim.o.virtualedit then
        create_scroll_augroup()
        old_virtualedit = nil
        return true
      end

      local line = vim.api.nvim_get_current_line()
      local virtcol = vim.fn.virtcol(".")
      if virtcol <= #line then
        create_scroll_augroup()
        vim.o.virtualedit = old_virtualedit
        old_virtualedit = nil
        return true
      end
    end,
  })
  vim.api.nvim_create_autocmd("OptionSet", {
    group = group,
    pattern = "virtualedit",
    callback = function()
      old_virtualedit = vim.v.option_new
    end,
  })
end

local function scroll_left(win, get_width)
  set_virtualedit()
  local virt_col = fn.virtcol(".")
  local wininfo = fn.getwininfo(api.nvim_get_current_win())[1]
  if wininfo.leftcol == 0 then
    return
  end
  local width = wininfo.width - wininfo.textoff
  local scroll_cel_count = math.min(get_width(width), wininfo.leftcol)
  local view = fn.winsaveview()
  view.leftcol = view.leftcol - scroll_cel_count
  fn.winrestview(view)
  vim.api.nvim_win_set_cursor(win, { view.lnum, virt_col - scroll_cel_count - 1 })
end

--- @param win integer
--- @param count integer
function M.page_left(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  count = math.floor(count)
  api.nvim_win_call(win, function()
    scroll_left(win, function(width)
      return count * width
    end)
  end)
end

local function scroll_right(get_width)
  set_virtualedit()
  local wininfo = fn.getwininfo(api.nvim_get_current_win())[1]
  local width = wininfo.width - wininfo.textoff
  local scroll_cel_count = get_width(width)
  local view = fn.winsaveview()
  view.leftcol = view.leftcol + scroll_cel_count
  view.col = view.col + scroll_cel_count
  fn.winrestview(view)
end

--- @param win integer
--- @param count integer
function M.page_right(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  count = math.floor(count)
  api.nvim_win_call(win, function()
    scroll_right(function(width)
      return count * width
    end)
  end)
end

--- @param win integer
--- @param count integer
function M.half_page_down(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  count = math.floor(count)
  api.nvim_win_call(win, function()
    local wininfo = fn.getwininfo(api.nvim_get_current_win())[1]
    local endline = fn.line("$")
    if endline == wininfo.botline then
      return
    end
    local line = fn.line(".")
    local scroll_line_count = math.min(math.floor((count * wininfo.height) / 2), endline - line)
    local view = fn.winsaveview()
    view.topline = view.topline + scroll_line_count
    view.lnum = view.lnum + scroll_line_count
    view.col = view.curswant
    fn.winrestview(view)
  end)
end

--- @param win integer
--- @param count integer
function M.half_page_up(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  count = math.floor(count)
  api.nvim_win_call(win, function()
    local wininfo = fn.getwininfo(api.nvim_get_current_win())[1]
    if wininfo.topline == 1 then
      return
    end
    local scroll_line_count = math.min(math.floor((count * wininfo.height) / 2), wininfo.topline - 1)
    local view = fn.winsaveview()
    view.topline = view.topline - scroll_line_count
    view.lnum = view.lnum - scroll_line_count
    view.col = view.curswant
    fn.winrestview(view)
  end)
end

--- @param win integer
--- @param count integer
function M.half_page_left(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  count = math.floor(count)
  api.nvim_win_call(win, function()
    scroll_left(win, function(width)
      return math.floor((count * width) / 2)
    end)
  end)
end

--- @param win integer
--- @param count integer
function M.half_page_right(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  count = math.floor(count)
  api.nvim_win_call(win, function()
    scroll_right(function(width)
      return math.floor((count * width) / 2)
    end)
  end)
end

return M
