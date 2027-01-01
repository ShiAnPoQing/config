--[[
页级滚动：
  1. 页级滚动的原因：1.可能要编辑某一页的具体位置的内容 2. 可能仅仅要预览而已(预览后，总要回去...)
  2. 预览是它的最低期许位置：预览完毕，我想回家，家在哪？

页级滚动强调的是滚动，因此预期是**仅滚动**

原生滚动：
  1. 无法满足预期： 非虚拟编辑水平滚动会撞墙(此状态光标无法移动到虚拟列，不能因为当前行太短，我就不能滚动？预览又不是只预览当前行)
  2. 预期之外：会移动 cursor

方案一: 手动计算：更新 view，更新 cursor

要求：
  1. scroll 必须尊重 fold、wrap等
      ✓ `nvim_win_text_height`
  2. scroll 必须尊重 char width、<tab>等
      ✓ `virtcol2col`
  3. cursor 必须像手动移动到该位置一样
      1. 虚拟编辑: cursor 相对 screen 保持静止
        ✓ 1. 重置 view.lnum, view.col, view.curswant, view.coladd: 不需要修改 curswant
        ✓ 2. `nvim_win_set_cursor`
        ✓ 3. motion: G, gk, gj
      2. 非虚拟编辑: cursor 必须尊重 curswant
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
--- @field up fun(count: integer)
--- @field down fun(count: integer)
--- @field left fun(count: integer)
--- @field right fun(count: integer)
--- @field page_up fun(count: integer)
--- @field page_down fun(count: integer)
--- @field page_left fun(count: integer)
--- @field page_right fun(count: integer)
--- @field half_page_up fun(count: integer)
--- @field half_page_down fun(count: integer)
--- @field half_page_left fun(count: integer)
--- @field half_page_right fun(count: integer)

--- @class my.win.scroll
--- @field up fun(win: integer, count: integer)
--- @field down fun(win: integer, count: integer)
--- @field left fun(win: integer, count: integer)
--- @field right fun(win: integer, count: integer)
--- @field page_up fun(win: integer, count: integer)
--- @field page_down fun(win: integer, count: integer)
--- @field page_left fun(win: integer, count: integer)
--- @field page_right fun(win: integer, count: integer)
--- @field half_page_up fun(win: integer, count: integer)
--- @field half_page_down fun(win: integer, count: integer)
--- @field half_page_left fun(win: integer, count: integer)
--- @field half_page_right fun(win: integer, count: integer)
local M = {}
local api = vim.api
local fn = vim.fn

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
--- @param count integer
function M.up(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  count = math.floor(count)
  if count == 0 then
    return
  end
  win = win == 0 and api.nvim_get_current_win() or win
  api.nvim_win_call(win, function()
    local key = count .. "<C-y>"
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
function M.down(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  count = math.floor(count)
  if count == 0 then
    return
  end
  win = win == 0 and api.nvim_get_current_win() or win
  api.nvim_win_call(win, function()
    local key = count .. "<C-e>"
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
function M.left(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  count = math.floor(count)
  if count == 0 then
    return
  end
  win = win == 0 and api.nvim_get_current_win() or win
  api.nvim_win_call(win, function()
    set_virtualedit()
    local key = count .. "zl"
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
--- @param count integer
function M.right(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  count = math.floor(count)
  if count == 0 then
    return
  end
  win = win == 0 and api.nvim_get_current_win() or win
  api.nvim_win_call(win, function()
    set_virtualedit()
    local key = count .. "zh"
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

    local wininfo = fn.getwininfo(win)[1]
    if wininfo.leftcol == 0 then
      return
    end
    vim.cmd("normal! " .. key .. count .. "h")
  end)
end

--- @param win integer
--- @param new_topline integer
--- @param new_skipcol integer
--- @param topline_to_curline_height integer
local function update_cursor(win, new_topline, new_skipcol, topline_to_curline_height)
  local new_lnum = api.nvim_win_text_height(win, {
    start_row = new_topline - 1,
    start_vcol = new_skipcol,
    max_height = topline_to_curline_height,
  }).end_row + 1
  vim.cmd("normal! " .. new_lnum .. "G")
  local new_virtcol = fn.virtcol(".") --[[@as integer]]
  local new_topline_to_curline_height = api.nvim_win_text_height(win, {
    start_row = new_topline - 1,
    start_vcol = new_skipcol,
    end_row = new_lnum - 1,
    end_vcol = new_virtcol,
  }).all
  if new_topline_to_curline_height > topline_to_curline_height then
    vim.cmd("normal! " .. (new_topline_to_curline_height - topline_to_curline_height) .. "gk")
  elseif new_topline_to_curline_height < topline_to_curline_height then
    vim.cmd("normal! " .. (topline_to_curline_height - new_topline_to_curline_height) .. "gj")
  end
end

--- @param win integer
--- @param end_row integer
--- @param end_vcol integer
--- @param max_height integer
--- @return {end_row:integer, end_vcol:integer}
local function nvim_text_height_rev(win, end_row, end_vcol, max_height)
  local height = 0
  --- @type boolean|nil
  local first = true
  while true do
    local prevline_text_height = api.nvim_win_text_height(win, {
      start_row = end_row,
      end_row = end_row,
      end_vcol = first and end_vcol or nil,
      max_height = max_height - height,
    })
    if first then
      first = nil
    end
    height = height + prevline_text_height.all
    if height > max_height then
      return {
        end_row = prevline_text_height.end_row,
        end_vcol = api.nvim_win_text_height(win, {
          start_row = prevline_text_height.end_row,
          max_height = prevline_text_height.all - (height - max_height) + 1,
        }).end_vcol,
      }
    end
    if prevline_text_height.end_row == 0 or height == max_height then
      return {
        end_row = prevline_text_height.end_row,
        end_vcol = prevline_text_height.all == 1 and prevline_text_height.end_vcol or api.nvim_win_text_height(win, {
          start_row = prevline_text_height.end_row,
          max_height = 1,
        }).end_vcol,
      }
    end

    end_row = prevline_text_height.end_row - 1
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
  local view = fn.winsaveview()
  local old_topline = view.topline
  local old_skipcol = view.skipcol
  local old_lnum = view.lnum
  local old_cursor_vcol = fn.virtcol(".") --[[@as integer]]
  local expect_scroll_height = math.floor(get_height(api.nvim_win_get_height(win)))
  -- [topline, curline] total = curline_to_topline_height
  local topline_to_curline_height = api.nvim_win_text_height(win, {
    start_row = old_topline - 1,
    start_vcol = old_skipcol,
    end_row = old_lnum - 1,
    end_vcol = old_cursor_vcol,
  }).all
  -- [topline, expect_topline] total = expect_scroll_height + 1
  local expect_topline = api.nvim_win_text_height(win, {
    start_vcol = old_skipcol,
    start_row = old_topline - 1,
    max_height = expect_scroll_height + 1,
  })
  local topline_to_endline_height = endline - (expect_topline.end_row + 1) + 1
  if topline_to_endline_height < topline_to_curline_height then
    expect_topline = nvim_text_height_rev(
      win,
      expect_topline.end_row,
      expect_topline.end_vcol,
      topline_to_curline_height - topline_to_endline_height + 1
    )
  end
  local new_topline = expect_topline.end_row + 1
  local new_topline_width = api.nvim_win_text_height(win, {
    start_row = new_topline - 1,
    end_row = new_topline - 1,
    end_vcol = expect_topline.end_vcol,
  }).all
  local new_skipcol = new_topline_width > 1
      and api.nvim_win_text_height(win, {
        start_row = new_topline - 1,
        max_height = new_topline_width - 1,
      }).end_vcol
    or 0
  update_cursor(win, new_topline, new_skipcol, topline_to_curline_height)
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
  local expect_scroll_height = math.floor(get_height(api.nvim_win_get_height(win)))
  local old_cursor_vcol = fn.virtcol(".") --[[@as integer]]
  local old_topline = view.topline
  local old_skipcol = view.skipcol
  local old_lnum = view.lnum
  local topline_to_curline_height = api.nvim_win_text_height(win, {
    start_row = old_topline - 1,
    start_vcol = old_skipcol,
    end_row = old_lnum - 1,
    end_vcol = old_cursor_vcol,
  }).all
  local expect_topline = nvim_text_height_rev(win, old_topline - 1, old_skipcol, expect_scroll_height)
  local new_topline = expect_topline.end_row + 1
  local new_topline_width = api.nvim_win_text_height(win, {
    start_row = new_topline - 1,
    end_row = new_topline - 1,
    end_vcol = expect_topline.end_vcol,
  }).all
  local new_skipcol = new_topline_width > 1
      and api.nvim_win_text_height(win, {
        start_row = new_topline - 1,
        max_height = new_topline_width - 1,
      }).end_vcol
    or 0
  update_cursor(win, new_topline, new_skipcol, topline_to_curline_height)
  view = fn.winsaveview()
  view.topline = new_topline
  view.skipcol = new_skipcol
  fn.winrestview(view)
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
  view.curswant = virtcol - 1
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
  view.curswant = virtcol - 1
  fn.winrestview(view)
end

--- @param win integer
--- @param count integer
function M.page_up(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  count = math.floor(count)
  if count == 0 then
    return
  end
  win = win == 0 and api.nvim_get_current_win() or win
  api.nvim_win_call(win, function()
    scroll_up(win, function(height)
      return count * height
    end)
  end)
end

--- @param win integer
--- @param count integer
function M.page_down(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  count = math.floor(count)
  if count == 0 then
    return
  end
  win = win == 0 and api.nvim_get_current_win() or win
  api.nvim_win_call(win, function()
    scroll_down(win, function(height)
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
  if count == 0 then
    return
  end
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
  if count == 0 then
    return
  end
  win = win == 0 and api.nvim_get_current_win() or win
  api.nvim_win_call(win, function()
    scroll_right(win, function(width)
      return count * width
    end)
  end)
end

--- @param win integer
--- @param count integer
function M.half_page_up(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  count = math.floor(count)
  if count == 0 then
    return
  end
  win = win == 0 and api.nvim_get_current_win() or win
  api.nvim_win_call(win, function()
    scroll_up(win, function(height)
      return (count * height) / 2
    end)
  end)
end

--- @param win integer
--- @param count integer
function M.half_page_down(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  count = math.floor(count)
  if count == 0 then
    return
  end
  win = win == 0 and api.nvim_get_current_win() or win
  api.nvim_win_call(win, function()
    scroll_down(win, function(height)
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
  if count == 0 then
    return
  end
  win = win == 0 and api.nvim_get_current_win() or win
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
  if count == 0 then
    return
  end
  win = win == 0 and api.nvim_get_current_win() or win
  api.nvim_win_call(win, function()
    scroll_right(win, function(width)
      return (count * width) / 2
    end)
  end)
end

return M
