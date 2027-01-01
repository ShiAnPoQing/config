--- @class (private) my.win.cursor.motion._shared
local M = {}

--- @param start_line integer
--- @return integer|nil
local function find_backward_paragraph_end(start_line)
  if start_line == 1 then
    return
  end
  local line = vim.api.nvim_buf_get_lines(0, start_line - 2, start_line - 1, true)[1]
  local lnum = start_line - 1
  if line:match("%S") then
    while true do
      if lnum < 1 then
        lnum = lnum + 1
        break
      end
      if not vim.api.nvim_buf_get_lines(0, lnum - 1, lnum, true)[1]:match("%S") then
        break
      end
      lnum = lnum - 1
    end
  end

  while true do
    if lnum < 1 then
      lnum = lnum + 1
      break
    end
    if vim.api.nvim_buf_get_lines(0, lnum - 1, lnum, true)[1]:match("%S") then
      break
    end
    lnum = lnum - 1
  end
  return lnum
end

--- @param count integer|nil
--- @return integer|nil
function M.find_backward_paragraph_end(count, start_line)
  count = count or 1
  start_line = start_line or vim.fn.line(".")
  local _start_line = start_line
  for _ = 1, count do
    local lnum = find_backward_paragraph_end(start_line)
    if not lnum then
      break
    end
    start_line = lnum
  end
  return start_line ~= _start_line and start_line or nil
end

--- @param start_line integer
--- @return integer|nil
local function find_forward_paragraph_end(start_line)
  local buf_line_count = vim.api.nvim_buf_line_count(0)
  if start_line == buf_line_count then
    return
  end
  local line = vim.api.nvim_buf_get_lines(0, start_line, start_line + 1, true)[1]
  local lnum = start_line + 1
  if not line:match("%S") then
    while true do
      if lnum > buf_line_count then
        break
      end
      if vim.api.nvim_buf_get_lines(0, lnum - 1, lnum, true)[1]:match("%S") then
        break
      end
      lnum = lnum + 1
    end
  end
  while true do
    if lnum > buf_line_count then
      break
    end
    if not vim.api.nvim_buf_get_lines(0, lnum - 1, lnum, true)[1]:match("%S") then
      break
    end
    lnum = lnum + 1
  end
  return lnum - 1
end

--- @param count integer|nil
--- @return integer|nil
function M.find_forward_paragraph_end(count, start_line)
  count = count or 1
  start_line = start_line or vim.fn.line(".")
  local _start_line = start_line
  for _ = 1, count do
    local lnum = find_forward_paragraph_end(start_line)
    if not lnum then
      break
    end
    start_line = lnum
  end
  return start_line ~= _start_line and start_line or nil
end

--- @param start_line integer
local function find_backward_paragraph_start(start_line)
  if start_line == 1 then
    return
  end
  local line = vim.api.nvim_buf_get_lines(0, start_line - 2, start_line - 1, true)[1]
  local lnum = start_line - 1
  if not line:match("%S") then
    while true do
      if lnum < 1 then
        break
      end
      if vim.api.nvim_buf_get_lines(0, lnum - 1, lnum, true)[1]:match("%S") then
        break
      end
      lnum = lnum - 1
    end
  end
  while true do
    if lnum < 1 then
      break
    end
    if not vim.api.nvim_buf_get_lines(0, lnum - 1, lnum, true)[1]:match("%S") then
      break
    end
    lnum = lnum - 1
  end
  return lnum + 1
end

--- @param count integer|nil
--- @param start_line integer|nil
--- @return integer|nil
function M.find_backward_paragraph_start(count, start_line)
  count = count or 1
  start_line = start_line or vim.fn.line(".")
  local _start_line = start_line
  for _ = 1, count do
    local lnum = find_backward_paragraph_start(start_line)
    if not lnum then
      break
    end
    start_line = lnum
  end
  return start_line ~= _start_line and start_line or nil
end

--- @param start_line integer
--- @return integer|nil
local function find_forward_paragraph_start(start_line)
  local buf_line_count = vim.api.nvim_buf_line_count(0)
  if start_line == buf_line_count then
    return
  end
  local line = vim.api.nvim_buf_get_lines(0, start_line, start_line + 1, true)[1]
  local lnum = start_line + 1
  if line:match("%S") then
    while true do
      if lnum > buf_line_count then
        lnum = lnum - 1
        break
      end
      if not vim.api.nvim_buf_get_lines(0, lnum - 1, lnum, true)[1]:match("%S") then
        break
      end
      lnum = lnum + 1
    end
  end
  while true do
    if lnum > buf_line_count then
      lnum = lnum - 1
      break
    end
    if vim.api.nvim_buf_get_lines(0, lnum - 1, lnum, true)[1]:match("%S") then
      break
    end
    lnum = lnum + 1
  end
  return lnum
end

--- @param count integer|nil
--- @return integer|nil
function M.find_forward_paragraph_start(count)
  count = count or 1
  local start_line = vim.fn.line(".")
  local _start_line = start_line
  for _ = 1, count do
    local lnum = find_forward_paragraph_start(start_line)
    if not lnum then
      break
    end
    start_line = lnum
  end
  return start_line ~= _start_line and start_line or nil
end

--- @param pattern string
--- @param offset fun(result: my.buf.search.Result): integer
--- @param kind "byte"|"char"
--- @return fun(count: integer, opts: table)
function M.create_pattern_motion(pattern, offset, kind)
  return function(count, opts)
    vim.validate("count", count, "number")
    vim.validate("opts", opts, "table", true)
    count = math.floor(count)
    if count == 0 then
      return
    end
    opts = opts or {}
    local wrap = opts.wrap == nil and my.o.cross_line or opts.wrap
    local win = vim.api.nvim_get_current_win()
    --- @type my.buf.search_position.Opts
    local search_position_opts = {
      backward = count < 0,
      kind = kind,
      offset = offset,
      limit = math.abs(count),
      strict = false,
    }
    my.win.cursor.update(win, function(cursor)
      if not wrap then
        search_position_opts.finish = cursor[1]
      end
      local pos = my.buf.search_position(pattern, cursor, search_position_opts)
      if pos then
        return pos
      end
      return cursor
    end, { mcursor = true, cursor = true })
  end
end

--- @param offset fun(result: my.buf.search.Result): integer
--- @param kind "byte"|"char"
--- @param big_word? boolean
--- @return fun(win: integer, count: integer, opts: table)
function M.create_word_motion(offset, kind, big_word)
  local search_word_position = big_word and my.buf.search_WORD_position or my.buf.search_word_position
  return function(win, count, opts)
    if vim.v.cascading then
      return
    end
    vim.validate("count", count, "number")
    vim.validate("opts", opts, "table", true)
    count = math.floor(count)
    if count == 0 then
      return
    end
    opts = opts or {}
    local wrap = opts.wrap == nil and my.o.cross_line or opts.wrap
    local buf = vim.api.nvim_win_get_buf(win)
    --- @type my.buf.search_word_position.Opts
    local search_position_opts = {
      backward = count < 0,
      kind = kind,
      offset = offset,
      limit = math.abs(count),
      strict = false,
      blank_as_word = true,
    }
    my.win.cursor.update(win, function(cursor)
      if not wrap then
        search_position_opts.finish = cursor[1]
      end
      local pos = search_word_position(cursor, search_position_opts)
      if pos then
        return pos
      end
      return cursor
    end, { mcursor = vim.bo[buf].follow, cursor = true })
  end
end

--- @param config my.win.cursor.motion.create_line_motion.Config|fun(ctx: {win: integer, buf: integer}): my.win.cursor.motion.create_line_motion.Config
--- @return my.win.cursor.motion.create_line_motion.internal.Config
local function resolve_config(config)
  local cfg = {}
  local prepare = config.prepare
  if type(prepare) == "function" then
    cfg.get_ctx = function(ctx)
      local dt = prepare(ctx)
      ctx.data = type(dt) == "table" and dt or {}
      return vim.deepcopy(ctx)
    end
  else
    cfg.get_ctx = function(ctx)
      ctx.data = prepare
      return vim.deepcopy(ctx)
    end
  end
  local col = config.col
  if type(col) == "function" then
    cfg.get_col = function(item, ctx)
      return col(item, ctx)
    end
  else
    cfg.get_col = function()
      return col
    end
  end
  return cfg
end

--- @param config my.win.cursor.motion.create_line_motion.Config
--- @return fun(win, count: integer, opts?: my.win.cursor.motion.line.Opts)
function M.create_line_motion(config)
  local cfg = resolve_config(config)
  return function(win, count, opts)
    vim.validate("win", win, "number")
    vim.validate("count", count, "number")
    vim.validate("opts", opts, "table", true)
    count = math.floor(count)
    opts = vim.deepcopy(opts or {})
    opts.smart = opts.smart ~= false
    local buf = vim.api.nvim_win_get_buf(win)
    local ctx = cfg.get_ctx({ win = win, buf = buf, opts = opts })
    my.win.cursor.update(win, function(cursor)
      local row = cursor[1]
      local item = { row = row, col = cursor[2], line = vim.api.nvim_buf_get_lines(buf, row - 1, row, false)[1] }
      return { row, cfg.get_col(item, ctx) }
    end, { mcursor = opts.mcursor, cursor = opts.cursor })
  end
end

return M
