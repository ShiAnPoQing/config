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

local function scroll_down(win, get_height)
  local wininfo = fn.getwininfo(win)[1]
  local endline = fn.line("$")
  if endline == wininfo.botline then
    return
  end
  local view = fn.winsaveview()
  local topline = view.topline
  local skipcol = view.skipcol
  local lnum = view.lnum
  local cursor_vcol = fn.virtcol(".")
  local total_text_height = api.nvim_win_text_height(win, {
    start_vcol = skipcol,
    start_row = topline - 1,
    end_row = endline - 1,
  }).all
  local cursor_text_height = api.nvim_win_text_height(win, {
    start_row = topline - 1,
    start_vcol = skipcol,
    end_row = lnum - 1,
    end_vcol = cursor_vcol --[[@as integer]],
  }).all
  local scroll_text_height =
    math.min(math.floor(get_height(api.nvim_win_get_height(win))), total_text_height - cursor_text_height)
  local top_pos = api.nvim_win_text_height(win, {
    start_row = topline - 1,
    start_vcol = skipcol,
    max_height = scroll_text_height + 1,
  })
  local new_topline = top_pos.end_row + 1
  local top_prev_pos = api.nvim_win_text_height(win, {
    start_row = topline - 1,
    start_vcol = skipcol,
    max_height = scroll_text_height,
  })
  local new_skipcol = top_prev_pos.end_row == new_topline - 1 and top_prev_pos.end_vcol or 0
  local cursor_pos = api.nvim_win_text_height(win, {
    start_row = new_topline - 1,
    start_vcol = new_skipcol,
    max_height = cursor_text_height,
  })
  local new_lnum = cursor_pos.end_row + 1
  vim.cmd("normal! " .. new_lnum .. "G")
  local new_cursor_text_height
  local new_virtcol = fn.virtcol(".") --[[@as integer]]
  if new_topline == new_lnum and new_virtcol < new_skipcol then
    new_cursor_text_height = -api.nvim_win_text_height(win, {
      start_row = new_topline - 1,
      start_vcol = new_virtcol - 1,
      end_row = new_lnum - 1,
      end_vcol = new_skipcol,
    }).all + 1
  else
    new_cursor_text_height = api.nvim_win_text_height(win, {
      start_row = new_topline - 1,
      start_vcol = new_skipcol,
      end_row = new_lnum - 1,
      end_vcol = new_virtcol,
    }).all
  end
  if new_cursor_text_height < cursor_text_height then
    vim.cmd("normal! " .. (cursor_text_height - new_cursor_text_height) .. "gj")
  elseif new_cursor_text_height > cursor_text_height then
    vim.cmd("normal! " .. (new_cursor_text_height - cursor_text_height) .. "gk")
  end
  view = fn.winsaveview()
  view.topline = new_topline
  view.skipcol = new_skipcol
  fn.winrestview(view)
end

local function scroll_up(win, get_height)
  local view = fn.winsaveview()
  if view.topline == 1 then
    return
  end
  local cursor_vcol = fn.virtcol(".")
  local topline = view.topline
  local skipcol = view.skipcol
  local lnum = view.lnum
  --- [[1, topline]]
  local total_text_height = api.nvim_win_text_height(win, {
    start_row = 0,
    end_row = topline - 1,
    end_vcol = skipcol,
  }).all
  -- --- [topline, curline]
  local cursor_text_height = api.nvim_win_text_height(win, {
    start_row = topline - 1,
    start_vcol = skipcol,
    end_row = lnum - 1,
    end_vcol = cursor_vcol --[[@as integer]],
  }).all
  local scroll_text_height = math.min(math.floor(get_height(api.nvim_win_get_height(win))), total_text_height)
  local target_text_height = total_text_height - scroll_text_height
  local top = api.nvim_win_text_height(win, {
    start_row = 0,
    max_height = target_text_height + 1,
  })
  local new_topline = top.end_row + 1
  local new_skipcol
  if target_text_height == 0 then
    new_skipcol = 0
  else
    local top_prev_pos = api.nvim_win_text_height(win, {
      start_row = 0,
      max_height = target_text_height,
    })
    new_skipcol = top_prev_pos.end_row == new_topline - 1 and top_prev_pos.end_vcol or 0
  end
  local cursor_pos = api.nvim_win_text_height(win, {
    start_row = new_topline - 1,
    start_vcol = new_skipcol,
    max_height = cursor_text_height,
  })
  local new_lnum = cursor_pos.end_row + 1
  vim.cmd("normal! " .. new_lnum .. "G")
  local new_cursor_text_height
  local new_virtcol = fn.virtcol(".") --[[@as integer]]
  if new_topline == new_lnum and new_virtcol < new_skipcol then
    new_cursor_text_height = -api.nvim_win_text_height(win, {
      start_row = new_topline - 1,
      start_vcol = new_virtcol - 1,
      end_row = new_lnum - 1,
      end_vcol = new_skipcol,
    }).all + 1
  else
    new_cursor_text_height = api.nvim_win_text_height(win, {
      start_row = new_topline - 1,
      start_vcol = new_skipcol,
      end_row = new_lnum - 1,
      end_vcol = new_virtcol,
    }).all
  end
  if new_cursor_text_height < cursor_text_height then
    vim.cmd("normal! " .. (cursor_text_height - new_cursor_text_height) .. "gj")
  elseif new_cursor_text_height > cursor_text_height then
    vim.cmd("normal! " .. (new_cursor_text_height - cursor_text_height) .. "gk")
  end
  view = fn.winsaveview()
  view.topline = new_topline
  view.skipcol = new_skipcol
  fn.winrestview(view)
end

local old_virtualedit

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

local function scroll_left(win, get_width)
  set_virtualedit()
  local wininfo = fn.getwininfo(win)[1]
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
    scroll_right(function(width)
      return (count * width) / 2
    end)
  end)
end

return M

-- if is_none_virtualedit() then
--   view.col = fn.virtcol2col(win, view.lnum, view.curswant + 1) - 1
-- else
--   local virtcol = fn.virtcol(".") --[[@as integer]]
--   local col = fn.virtcol2col(win, view.lnum, virtcol)
--   view.col = col - 1
--   view.coladd = virtcol - fn.virtcol({ view.lnum, col })
-- end
