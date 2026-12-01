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

local function get_row_start_vcol(win, start_row, start_vcol, height, target_row)
  if height <= 1 then
    return start_vcol
  end

  local prev = api.nvim_win_text_height(win, {
    start_row = start_row,
    start_vcol = start_vcol,
    max_height = height - 1,
  })

  return prev.end_row == target_row and prev.end_vcol or 0
end

local function compute_view_col(win, view, old_view, cursor_vcol, cursor_text_height, cursor_pos)
  local old_row_start =
    get_row_start_vcol(win, old_view.topline - 1, old_view.skipcol, cursor_text_height, old_view.lnum - 1)
  local new_row_start = get_row_start_vcol(win, view.topline - 1, view.skipcol, cursor_text_height, view.lnum - 1)

  local function get_relative_virtcol()
    local relative_vcol = cursor_vcol - 1 - old_row_start
    return new_row_start + relative_vcol + 1
  end

  local virtcol
  if old_row_start ~= 0 then
    virtcol = get_relative_virtcol()
  else
    if new_row_start ~= 0 then
      -- local relative_vcol = cursor_vcol - 1 - old_row_start
      -- if relative_vcol > view.curswant then
      --   vim.print("hao")
      --   virtcol = math.min(new_row_start + relative_vcol, cursor_pos.end_vcol) + 1
      -- else
      --   virtcol = view.curswant + 1
      -- end
      virtcol = get_relative_virtcol()
    else
      virtcol = view.curswant + 1
    end
  end

  return fn.virtcol2col(win, view.lnum, virtcol) - 1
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

  --- [[topline, curline], endline]
  local total_text_height = api.nvim_win_text_height(win, {
    start_vcol = skipcol,
    start_row = topline - 1,
    end_row = endline - 1,
  }).all
  -- --- [topline, curline]
  local cursor_text_height = api.nvim_win_text_height(win, {
    start_row = topline - 1,
    start_vcol = skipcol,
    end_row = lnum - 1,
    end_vcol = cursor_vcol --[[@as integer]],
  }).all
  -- --- +1 because max_height includes the starting screen row.
  local scroll_text_height = math.min(
    math.floor(get_height(api.nvim_win_get_height(win))),
    total_text_height - cursor_text_height
  ) + 1
  local top_pos = api.nvim_win_text_height(win, {
    start_row = topline - 1,
    start_vcol = skipcol,
    max_height = scroll_text_height,
  })
  view.topline = top_pos.end_row + 1
  view.skipcol = top_pos.end_vcol
  local cursor_pos = api.nvim_win_text_height(win, {
    start_row = view.topline - 1,
    start_vcol = view.skipcol,
    max_height = cursor_text_height,
  })
  view.lnum = cursor_pos.end_row + 1
  view.col = compute_view_col(win, view, {
    topline = topline,
    skipcol = skipcol,
    lnum = lnum,
  }, cursor_vcol, cursor_text_height, cursor_pos)
  view.coladd = 0
  fn.winrestview(view)
end

local function scroll_up(win, get_height)
  local view = fn.winsaveview()
  if view.topline == 1 then
    return
  end
  local topline = view.topline
  local skipcol = view.skipcol
  local cursor_vcol = fn.virtcol(".")
  local lnum = view.lnum
  --- [[1, topline]]
  local total_text_height = api.nvim_win_text_height(win, {
    start_row = 0,
    end_row = topline - 1,
    end_vcol = 0,
  }).all
  --- [topline, curline]
  local cursor_text_height = api.nvim_win_text_height(win, {
    start_row = topline - 1,
    start_vcol = skipcol,
    end_row = lnum - 1,
    end_vcol = fn.virtcol(".") --[[@as integer]],
  }).all
  local scroll_text_height = math.min(math.floor(get_height(api.nvim_win_get_height(win))), total_text_height - 1)
  local target_text_height = total_text_height - scroll_text_height + 1
  local top = api.nvim_win_text_height(win, {
    start_row = 0,
    max_height = target_text_height,
  })
  view.topline = top.end_row + 1
  view.skipcol = top.end_vcol
  local cursor_pos = api.nvim_win_text_height(win, {
    start_row = view.topline - 1,
    start_vcol = view.skipcol,
    max_height = cursor_text_height,
  })
  view.lnum = cursor_pos.end_row + 1
  view.col = compute_view_col(win, view, {
    topline = topline,
    skipcol = skipcol,
    lnum = lnum,
  }, cursor_vcol, cursor_text_height, cursor_pos)
  view.coladd = 0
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
