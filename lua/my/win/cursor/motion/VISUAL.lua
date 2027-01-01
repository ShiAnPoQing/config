--- @class my._win.cursor.motion.VISUAL
--- @field word_start fun(count: integer, opts?: my.win.cursor.motion.word.Opts)
--- @field word_end fun(count: integer, opts?: my.win.cursor.motion.word.Opts)
--- @field WORD_start fun(count: integer, opts?: my.win.cursor.motion.word.Opts)
--- @field WORD_end fun(count: integer, opts?: my.win.cursor.motion.word.Opts)
--- @field non_blank_line_start fun(count: integer, opts?: my.win.cursor.motion.non_blank_line_start.Opts)
--- @field non_blank_line_end fun(count: integer, opts?: my.win.cursor.motion.non_blank_line_end.Opts)
--- @field line_start fun(count: integer, opts?: my.win.cursor.motion.line_start.Opts)
--- @field line_end fun(count: integer, opts?: my.win.cursor.motion.line_end.Opts)
--- @field paragraph_start fun(count: integer, opts?: my.win.cursor.motion.paragraph_start.Opts)
--- @field paragraph_end fun(count: integer, opts?: my.win.cursor.motion.paragraph_end.Opts)

--- @class my.win.cursor.motion.VISUAL
--- @field word_start fun(win: integer, count: integer, opts?: my.win.cursor.motion.word.Opts)
--- @field word_end fun(win: integer, count: integer, opts?: my.win.cursor.motion.word.Opts)
--- @field WORD_start fun(win: integer, count: integer, opts?: my.win.cursor.motion.word.Opts)
--- @field WORD_end fun(win: integer, count: integer, opts?: my.win.cursor.motion.word.Opts)
--- @field non_blank_line_start fun(win: integer, count: integer, opts?: my.win.cursor.motion.non_blank_line_start.Opts)
--- @field non_blank_line_end fun(win: integer, count: integer, opts?: my.win.cursor.motion.non_blank_line_end.Opts)
--- @field line_start fun(win: integer, count: integer, opts?: my.win.cursor.motion.line_start.Opts)
--- @field line_end fun(win: integer, count: integer, opts?: my.win.cursor.motion.line_end.Opts)
--- @field paragraph_start fun(win: integer, count: integer, opts?: my.win.cursor.motion.paragraph_start.Opts)
--- @field paragraph_end fun(win: integer, count: integer, opts?: my.win.cursor.motion.paragraph_end.Opts)
local M = {}
local api = vim.api
local fn = vim.fn

--- @param win integer
--- @param count integer
function M.paragraph_end(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  count = math.floor(count)
  if count == 0 then
    return
  end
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
end

--- @param win integer
--- @param count integer
function M.paragraph_start(win, count)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  count = math.floor(count)
  if count == 0 then
    return
  end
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
end

--- Use cascading
--- @param win integer
--- @param count integer
--- @param opts? my.win.cursor.motion.word.Opts
function M.word_start(win, count, opts)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  vim.validate("opts", opts, "table", true)
  count = math.floor(count)
  if count == 0 then
    return
  end
  local backward = count < 0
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
  my.win.cursor.update(win, function(cursor)
    local pos = my.buf[buf].search_word_position(cursor, search_opts)
    if not pos then
      return cursor
    end
    local col = pos[2]
    if count > 0 and cursor[1] == pos[1] and col > cursor[2] + 1 then
      return { pos[1], col - 1 }
    end
    return pos
  end, { mcursor = false, cursor = true })
end

--- Use cascading
--- @param win integer
--- @param count integer
--- @param opts? my.win.cursor.motion.word.Opts
function M.WORD_start(win, count, opts)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  vim.validate("opts", opts, "table", true)
  count = math.floor(count)
  if count == 0 then
    return
  end
  local backward = count < 0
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
  my.win.cursor.update(win, function(cursor)
    local pos = my.buf[buf].search_WORD_position(cursor, search_opts)
    if not pos then
      return cursor
    end
    local col = pos[2]
    if count > 0 and cursor[1] == pos[1] and col > cursor[2] + 1 then
      return { pos[1], col - 1 }
    end
    return pos
  end, { mcursor = false, cursor = true })
end

--- Use cascading
--- @param win integer
--- @param count integer
--- @param opts? my.win.cursor.motion.word.Opts
function M.word_end(win, count, opts)
  if vim.v.cascading then
    return
  end
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  vim.validate("opts", opts, "table", true)
  count = math.floor(count)
  if count == 0 then
    return
  end
  opts = opts or {}
  local backward = count < 0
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
  my.win.cursor.update(win, function(cursor)
    local pos = my.buf[buf].search_word_position(cursor, search_opts)
    if not pos then
      return cursor
    end
    local col = pos[2]
    if backward and cursor[1] == pos[1] and col < cursor[2] - 1 then
      return { pos[1], col + 1 }
    end
    return pos
  end, { mcursor = false, cursor = true })
end

--- Use cascading
--- @param win integer
--- @param count integer
--- @param opts? my.win.cursor.motion.word.Opts
function M.WORD_end(win, count, opts)
  vim.validate("win", win, "number")
  vim.validate("count", count, "number")
  vim.validate("opts", opts, "table", true)
  count = math.floor(count)
  if count == 0 then
    return
  end
  opts = opts or {}
  local backward = count < 0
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
  my.win.cursor.update(win, function(cursor)
    local pos = my.buf[buf].search_WORD_position(cursor, search_opts)
    if not pos then
      return cursor
    end
    local col = pos[2]
    if backward and cursor[1] == pos[1] and col < cursor[2] - 1 then
      return { pos[1], col + 1 }
    end
    return pos
  end, { mcursor = false, cursor = true })
end

--- @param win integer
--- @param count integer
--- @param opts? my.win.cursor.motion.line_start.Opts
function M.line_start(win, count, opts)
  --- cascading
  vim.validate("win", win, "number")
  vim.validate("opts", opts, "table", true)
  opts = opts or {}
  opts.mcursor = false
  my.win.cursor.motion.NORMAL.line_start(win, count, opts)
end

--- @param win integer
--- @param count integer
--- @param opts? my.win.cursor.motion.line_end.Opts
function M.line_end(win, count, opts)
  --- cascading
  vim.validate("win", win, "number")
  vim.validate("opts", opts, "table", true)
  opts = opts or {}
  opts.mcursor = false
  my.win.cursor.motion.NORMAL.line_end(win, count, opts)
end

--- @param win integer
--- @param count integer
--- @param opts? my.win.cursor.motion.non_blank_line_start.Opts
function M.non_blank_line_start(win, count, opts)
  --- cascading
  vim.validate("win", win, "number")
  vim.validate("opts", opts, "table", true)
  opts = opts or {}
  opts.mcursor = false
  my.win.cursor.motion.NORMAL.non_blank_line_start(win, count, opts)
end

--- @param win integer
--- @param count integer
--- @param opts? my.win.cursor.motion.non_blank_line_end.Opts
function M.non_blank_line_end(win, count, opts)
  --- cascading
  vim.validate("win", win, "number")
  vim.validate("opts", opts, "table", true)
  opts = opts or {}
  opts.mcursor = false
  my.win.cursor.motion.NORMAL.non_blank_line_end(win, count, opts)
end

return M
