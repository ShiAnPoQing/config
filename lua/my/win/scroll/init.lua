--[[
原生滚动：
  1. 不能完全保证 cursor 相对于 screen 不变
  2. non-virtual-edit: 限制了水平滚动(cursor can't move to virt col)

方案一: 手动计算：更新 view，更新 cursor

要求：
  1. scroll 必须尊重 fold、wrap等
      ✓ `nvim_win_text_height`
  2. scroll 必须尊重 char width、<tab>等
      ✓ `virtcol2col`
  3. cursor 必须尊重 neovim，就像手动移动到该位置一样
      1. virtual-edit: cursor 相对 screen 保持静止
        ✓ 1. 重置 view.lnum, view.col, view.curswant, view.coladd: 不需要修改 curswant
        ✓ 2. `nvim_win_set_cursor`
        ✓ 3. motion: G, gk, gj
      2. non-virtual-edit: cursor 必须尊重 curswant
        ✗ 1. 重置 view.lnum, view.col, view.curswant, view.coladd: 难以完全保证 curswant 正确性
        ✗ 2. `nvim_win_set_cursor`: 难以完全保证 curswant 正确性
        ✓ 3. motion: G, gk, gj: 就像手动移动到该位置一样

对于垂直滚动：
  1. 更新 view.topline
  2. 更新光标位置

对于水平滚动： 总是需要设置 virtualedit
  1. 更新 view.leftcol
  2. 更新光标水平位置

方案二：利用原生滚动命令(like <C-y><C-e><C-d><C-u><C-f><C-b>)
--]]

--- @class my._win.scroll
--- @field up fun(count)
--- @field down fun(count)
--- @field left fun(count)
--- @field right fun(count)
--- @field page_up fun(count)
--- @field page_down fun(count)
--- @field page_left fun(count)
--- @field page_right fun(count)
--- @field half_page_up fun(count)
--- @field half_page_down fun(count)
--- @field half_page_left fun(count)
--- @field half_page_right fun(count)

--- @class my.win.scroll
local M = {}
local api = vim.api
local fn = vim.fn

--- @return boolean
local function is_virtualedit()
  ---@diagnostic disable-next-line: param-type-mismatch
  local virtualedit = vim.opt.virtualedit:get() --[[@as table<string>]]
  if #virtualedit == 0 then
    return false
  end
  for _, value in ipairs(virtualedit) do
    if value == "none" or value == "NONE" then
      return false
    end
  end
  return true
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

--- @param win integer
--- @param text_height integer
--- @return integer, integer
local function scroll_up_compute_topline(win, text_height)
  local topline_pos = api.nvim_win_text_height(win, {
    start_row = 0,
    max_height = text_height + 1,
  })
  local topline = topline_pos.end_row + 1
  local skipcol
  if text_height == 0 then
    skipcol = 0
  else
    local topline_prev_pos = api.nvim_win_text_height(win, {
      start_row = 0,
      max_height = text_height,
    })
    skipcol = topline_prev_pos.end_row == topline - 1 and topline_prev_pos.end_vcol or 0
  end
  return topline, skipcol
end

--- @param win integer
--- @param old_topline integer
--- @param old_skipcol integer
--- @param text_height integer
--- @return integer, integer
local function scroll_down_compute_topline(win, old_topline, old_skipcol, text_height)
  local topline_pos = api.nvim_win_text_height(win, {
    start_row = old_topline - 1,
    start_vcol = old_skipcol,
    max_height = text_height + 1,
  })
  local topline = topline_pos.end_row + 1
  local topline_prev_line_pos = api.nvim_win_text_height(win, {
    start_row = old_topline - 1,
    start_vcol = old_skipcol,
    max_height = text_height,
  })
  local skipcol = topline_prev_line_pos.end_row == topline - 1 and topline_prev_line_pos.end_vcol or 0
  return topline, skipcol
end

--- @param win integer
--- @param new_topline integer
--- @param new_skipcol integer
--- @param topline_to_curline_text_height integer
local function update_cursor(win, new_topline, new_skipcol, topline_to_curline_text_height)
  local new_lnum = api.nvim_win_text_height(win, {
    start_row = new_topline - 1,
    start_vcol = new_skipcol,
    max_height = topline_to_curline_text_height,
  }).end_row + 1
  vim.cmd("normal! " .. new_lnum .. "G")
  local new_topline_to_curline_text_height
  local new_virtcol = fn.virtcol(".") --[[@as integer]]
  if new_topline == new_lnum and new_virtcol < new_skipcol then
    new_topline_to_curline_text_height = -api.nvim_win_text_height(win, {
      start_row = new_topline - 1,
      start_vcol = new_virtcol - 1,
      end_row = new_lnum - 1,
      end_vcol = new_skipcol,
    }).all + 1
  else
    new_topline_to_curline_text_height = api.nvim_win_text_height(win, {
      start_row = new_topline - 1,
      start_vcol = new_skipcol,
      end_row = new_lnum - 1,
      end_vcol = new_virtcol,
    }).all
  end
  if new_topline_to_curline_text_height < topline_to_curline_text_height then
    vim.cmd("normal! " .. (topline_to_curline_text_height - new_topline_to_curline_text_height) .. "gj")
  elseif new_topline_to_curline_text_height > topline_to_curline_text_height then
    vim.cmd("normal! " .. (new_topline_to_curline_text_height - topline_to_curline_text_height) .. "gk")
  end
end

--- @param win integer
--- @param get_height fun(height: integer): number
local function scroll_down(win, get_height)
  local wininfo = fn.getwininfo(win)[1]
  local endline = fn.line("$")
  -- 底行可视，不再滚动
  if endline == wininfo.botline then
    return
  end

  local mode = vim.api.nvim_get_mode().mode
  -- if mode == "i" then
  --   return
  -- end

  local view = fn.winsaveview()
  local old_topline = view.topline
  local old_skipcol = view.skipcol
  local old_lnum = view.lnum
  local old_cursor_vcol = fn.virtcol(".") --[[@as integer]]

  local topline_to_endline_text_height = api.nvim_win_text_height(win, {
    start_vcol = old_skipcol,
    start_row = old_topline - 1,
    end_row = endline - 1,
  }).all
  local topline_to_curline_text_height = api.nvim_win_text_height(win, {
    start_row = old_topline - 1,
    start_vcol = old_skipcol,
    end_row = old_lnum - 1,
    end_vcol = old_cursor_vcol,
  }).all
  local scroll_text_height = math.min(
    math.floor(get_height(api.nvim_win_get_height(win))),
    topline_to_endline_text_height - topline_to_curline_text_height
  )
  local new_topline, new_skipcol = scroll_down_compute_topline(win, old_topline, old_skipcol, scroll_text_height)
  update_cursor(win, new_topline, new_skipcol, topline_to_curline_text_height)
  view = fn.winsaveview()
  view.topline = new_topline
  view.skipcol = new_skipcol
  fn.winrestview(view)
end

--- @param win integer
--- @param get_height fun(height: integer): number
local function scroll_up(win, get_height)
  local view = fn.winsaveview()
  --- 首行可视，不再滚动
  if view.topline == 1 then
    return
  end
  local old_cursor_vcol = fn.virtcol(".")
  local old_topline = view.topline
  local old_skipcol = view.skipcol
  local old_lnum = view.lnum
  local firstline_to_topline_text_height = api.nvim_win_text_height(win, {
    start_row = 0,
    end_row = old_topline - 1,
    end_vcol = old_skipcol,
  }).all
  local topline_to_curline_text_height = api.nvim_win_text_height(win, {
    start_row = old_topline - 1,
    start_vcol = old_skipcol,
    end_row = old_lnum - 1,
    end_vcol = old_cursor_vcol --[[@as integer]],
  }).all
  local scroll_text_height =
    math.min(math.floor(get_height(api.nvim_win_get_height(win))), firstline_to_topline_text_height)
  local target_text_height = firstline_to_topline_text_height - scroll_text_height
  local new_topline, new_skipcol = scroll_up_compute_topline(win, target_text_height)
  update_cursor(win, new_topline, new_skipcol, topline_to_curline_text_height)
  view = fn.winsaveview()
  view.topline = new_topline
  view.skipcol = new_skipcol
  fn.winrestview(view)
end

local old_virtualedit

--- @return integer
local function create_scroll_augroup()
  return api.nvim_create_augroup("my.win.scroll", { clear = true })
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
  api.nvim_create_autocmd("CursorMoved", {
    group = group,
    callback = function()
      if old_virtualedit == vim.o.virtualedit then
        create_scroll_augroup()
        old_virtualedit = nil
        return true
      end

      local line = api.nvim_get_current_line()
      local virtcol = fn.virtcol(".")
      if virtcol <= #line then
        create_scroll_augroup()
        vim.o.virtualedit = old_virtualedit
        old_virtualedit = nil
        return true
      end
    end,
  })
  api.nvim_create_autocmd("OptionSet", {
    group = group,
    pattern = "virtualedit",
    callback = function()
      old_virtualedit = vim.v.option_new
    end,
  })
end

--- @param win integer
--- @param get_width fun(width: integer): number
local function scroll_left(win, get_width)
  set_virtualedit()
  local wininfo = fn.getwininfo(win)[1]
  --- 首列可视，不再滚动
  if wininfo.leftcol == 0 then
    return
  end
  local width = wininfo.width - wininfo.textoff
  local scroll_cel_count = math.min(math.floor(get_width(width)), wininfo.leftcol)
  local view = fn.winsaveview()
  view.leftcol = view.leftcol - scroll_cel_count
  local virtcol = fn.virtcol(".") - scroll_cel_count
  local col = fn.virtcol2col(win, view.lnum, virtcol)
  local col_virtcol = fn.virtcol({ view.lnum, col })
  view.col = col - 1
  view.coladd = virtcol - col_virtcol
  fn.winrestview(view)
end

--- @param win integer
--- @param get_width fun(width: integer): number
local function scroll_right(win, get_width)
  set_virtualedit()
  local wininfo = fn.getwininfo(win)[1]
  local width = wininfo.width - wininfo.textoff
  local scroll_count = math.floor(get_width(width))
  local view = fn.winsaveview()
  view.leftcol = view.leftcol + scroll_count
  local virtcol = fn.virtcol(".") + scroll_count
  local col = fn.virtcol2col(win, view.lnum, virtcol)
  local col_virtcol = fn.virtcol({ view.lnum, col })
  view.col = col - 1
  view.coladd = virtcol - col_virtcol
  fn.winrestview(view)
end

--- @param win integer
--- @param count integer
function M.page_down(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  count = math.floor(count)
  win = win == 0 and api.nvim_get_current_win() or win
  api.nvim_win_call(win, function()
    scroll_down(win, function(height)
      return count * height
    end)
  end)
end

--- @param win integer
--- @param count integer
function M.page_up(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  count = math.floor(count)
  win = win == 0 and api.nvim_get_current_win() or win
  api.nvim_win_call(win, function()
    scroll_up(win, function(height)
      return count * height
    end)
  end)
end

--- @param win integer
--- @param count integer
function M.page_left(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  count = math.floor(count)
  win = win == 0 and api.nvim_get_current_win() or win
  api.nvim_win_call(win, function()
    scroll_left(win, function(width)
      return count * width
    end)
  end)
end

--- @param win integer
--- @param count integer
function M.page_right(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  count = math.floor(count)
  win = win == 0 and api.nvim_get_current_win() or win
  api.nvim_win_call(win, function()
    scroll_right(win, function(width)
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
    scroll_down(win, function(height)
      return (count * height) / 2
    end)
  end)
end

--- @param win integer
--- @param count integer
function M.half_page_up(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  count = math.floor(count)
  api.nvim_win_call(win, function()
    scroll_up(win, function(height)
      return (count * height) / 2
    end)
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
      return (count * width) / 2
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
    scroll_right(win, function(width)
      return (count * width) / 2
    end)
  end)
end

return M
