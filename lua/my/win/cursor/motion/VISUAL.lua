--- @class my.win.cursor.motion.VISUAL
local M = {}
local api = vim.api
local fn = vim.fn

--- @param count integer
function M.paragraph_end(count)
  vim.validate("count", count, "number")
  count = math.floor(count)
  if count == 0 then
    return
  end
  local win = api.nvim_get_current_win()
  api.nvim_win_call(win, function()
    local view = fn.winsaveview()
    local _shared = my.win.cursor.motion._shared --[[@as my.win.cursor.motion._shared]]
    local compute_row = count < 0 and _shared.find_backward_paragraph_end or _shared.find_forward_paragraph_end
    local lnum = compute_row(math.abs(count))
    if not lnum then
      return
    end
    if count < 0 and lnum ~= 1 then
      lnum = lnum + 1
    end
    api.nvim_win_set_cursor(win, { lnum, view.curswant })
    fn.winrestview({ curswant = view.curswant })
  end)
end

--- @param count integer
function M.paragraph_start(count)
  vim.validate("count", count, "number")
  count = math.floor(count)
  if count == 0 then
    return
  end
  local win = api.nvim_get_current_win()
  api.nvim_win_call(win, function()
    local view = fn.winsaveview()
    local _shared = my.win.cursor.motion._shared --[[@as my.win.cursor.motion._shared]]
    local compute_row = count < 0 and _shared.find_backward_paragraph_start or _shared.find_forward_paragraph_start
    local lnum = compute_row(math.abs(count))
    if not lnum then
      return
    end
    local buf = api.nvim_win_get_buf(win)
    if count > 0 and lnum ~= api.nvim_buf_line_count(buf) then
      lnum = lnum - 1
    end
    api.nvim_win_set_cursor(win, { lnum, view.curswant })
    fn.winrestview({ curswant = view.curswant })
  end)
end

--- @param count integer
--- @param opts? my.win.cursor.motion.WordMotion.Opts
function M.word_start(count, opts)
  vim.validate("count", count, "number")
  vim.validate("opts", opts, "table", true)
  count = math.floor(count)
  if count == 0 then
    return
  end
  local backward = count < 0
  local win = vim.api.nvim_get_current_win()
  local buf = vim.api.nvim_win_get_buf(win)
  opts = opts or {}

  --- @type my.buf.search_word_position.Opts
  local search_opts = {
    limit = math.abs(count),
    backward = backward,
    kind = "byte",
    strict = false,
    offset = function()
      return 0
    end,
  }
  my.win[win].cursor.update(function(cursor)
    local pos = my.buf[buf].search_word_position(cursor, search_opts)
    if not pos then
      return cursor
    end
    local col = pos[2]
    if count > 0 and cursor[1] == pos[1] and col > cursor[2] + 1 then
      return { pos[1], col - 1 }
    end
    return pos
  end, { mcursor = true })
end

--- @param count integer
--- @param opts? my.win.cursor.motion.WordMotion.Opts
function M.word_end(count, opts)
  vim.validate("count", count, "number")
  vim.validate("opts", opts, "table", true)
  count = math.floor(count)
  if count == 0 then
    return
  end
  opts = opts or {}
  local backward = count < 0
  local win = vim.api.nvim_get_current_win()
  local buf = vim.api.nvim_win_get_buf(win)
  --- @type my.buf.search_word_position.Opts
  local search_opts = {
    limit = math.abs(count),
    backward = backward,
    kind = "byte",
    strict = false,
    offset = function(r)
      return vim.fn.strcharlen(r.text) - 1
    end,
  }
  my.win[win].cursor.update(function(cursor)
    local pos = my.buf[buf].search_word_position(cursor, search_opts)
    if not pos then
      return cursor
    end
    local col = pos[2]
    if backward and cursor[1] == pos[1] and col < cursor[2] - 1 then
      return { pos[1], col + 1 }
    end
    return pos
  end, { mcursor = true })
end

return M
