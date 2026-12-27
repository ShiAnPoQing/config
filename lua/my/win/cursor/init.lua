--- @class my.win.cursor
--- @field motion my.win.cursor.motion
local M = my.module.defer_require("my.win.cursor", {
  motion = {
    scope = true,
  },
})
local api = vim.api
local fn = vim.fn

--- @param pattern string
--- @return boolean
function M.at_pattern(pattern)
  vim.validate("pattern", pattern, "string")
  local win = api.nvim_get_current_win()
  return api.nvim_win_call(win, function()
    local col = fn.col(".")
    local word = fn.matchstrpos(api.nvim_get_current_line(), pattern, col - 1)
    local start = word[2]
    if start == -1 then
      return false
    end
    if start == col - 1 then
      return true
    end
    return false
  end)
end

--- @param pattern string
--- @return boolean
function M.at_pattern_start(pattern)
  vim.validate("pattern", pattern, "string")
  local win = api.nvim_get_current_win()
  return api.nvim_win_call(win, function()
    local _, col = unpack(api.nvim_win_get_cursor(win))
    local r_line = api.nvim_get_current_line():reverse()

    local word = fn.matchstrpos(r_line, pattern, #r_line - col - 1)
    local start = word[2]
    local end_ = word[3]
    if start ~= -1 then
      local _start = #r_line - start - 1
      local _end_ = #r_line - end_ + 1
      if _start == col and _end_ == _start + 1 then
        return true
      end
    end
    return false
  end)
end

--- @param pattern string
--- @return boolean
function M.at_pattern_end(pattern)
  vim.validate("pattern", pattern, "string")
  local win = api.nvim_get_current_win()
  return api.nvim_win_call(win, function()
    local _, col = unpack(api.nvim_win_get_cursor(win))
    local line = api.nvim_get_current_line()
    local word = fn.matchstrpos(line, pattern, col)
    local start = word[2]
    local end_ = word[3]
    if start ~= -1 then
      if start == col and end_ == start + 1 then
        return true
      end
    end
    return false
  end)
end

local word_pattern = [[\(\%(\%(\k\)\@!\S\)\+\)\|\(\k\+\)]]
local WORD_pattern = [[\S\+]]

--- @return boolean
function M.at_word()
  return M.at_pattern(word_pattern)
end

--- @return boolean
function M.at_word_start()
  return M.at_pattern_start(word_pattern)
end

--- @return boolean
function M.at_word_end()
  return M.at_pattern_end(word_pattern)
end

--- @return boolean
function M.at_WORD()
  return M.at_pattern(WORD_pattern)
end

--- @return boolean
function M.at_WORD_start()
  return M.at_pattern_start(WORD_pattern)
end

--- @return boolean
function M.at_WORD_end()
  return M.at_pattern_end(WORD_pattern)
end

--- @param pattern string
--- @param opts? my.buf.search.Opts
--- @return my.buf.search.Result[]
function M.search(pattern, opts)
  local win = api.nvim_get_current_win()
  return my.buf.search(pattern, api.nvim_win_get_cursor(win), opts)
end

--- @param opts? my.buf.search.Opts
--- @return my.buf.search.Result[]
function M.search_word(opts)
  return M.search(word_pattern, opts)
end

--- @param opts? my.buf.search.Opts
--- @return my.buf.search.Result[]
function M.search_WORD(opts)
  return M.search(WORD_pattern, opts)
end

--- @class my.win.cursor.search_cword.Opts
--- @field kind? "byte"|"char"

--- @param opts? my.win.cursor.search_cword.Opts
function M.search_cword(opts)
  vim.validate("opts", opts, "table", true)
  opts = opts or {}
  local win = api.nvim_get_current_win()
  local cursor = api.nvim_win_get_cursor(win)
  return my.buf.search(word_pattern, cursor, {
    strict = false,
    finish = cursor,
    kind = opts.kind,
  })[1]
end

--- @param opts? my.win.cursor.search_cword.Opts
function M.search_cWORD(opts)
  vim.validate("opts", opts, "table", true)
  opts = opts or {}
  local win = api.nvim_get_current_win()
  local cursor = api.nvim_win_get_cursor(win)
  return my.buf.search(WORD_pattern, cursor, {
    finish = cursor,
    kind = opts.kind,
  })[1]
end

--- @param count integer
function M.switch(count)
  vim.validate("count", count, "number")
  count = count and math.floor(count)
  if count == 0 then
    return
  end
  local win = vim.api.nvim_get_current_win()
  local buf = vim.api.nvim_win_get_buf(win)
  if not my.buf[buf].mcursor.exist() then
    return
  end
  vim.cmd(string.format("normal! Q%s%sCQ", tostring(math.abs(count)), count > 0 and "]" or "["))
end

--- @param pos [integer, integer]
function M.add(pos)
  local buf = vim.api.nvim_win_get_buf(vim.api.nvim_get_current_win())
  my.buf[buf].mcursor.add(pos)
end

--- @param pos nil|table
--- @return nil|table
local function check_pos(pos)
  if pos == nil then
    return
  end
  vim.validate("pos", pos, "table")
  if #pos == 0 then
    return
  end
  if not (type(pos[1]) == "number" and type(pos[2]) == "number") then
    error("pos must be [integer, integer]", 2)
  end
  return pos
end

--- @param id integer -1 for primary cursor
--- @param pos nil|{}|[integer, integer]|fun(cursor: [integer, integer]): nil|{}|[integer, integer] nil for nothing to do, {} for del multicursor, [row(1), col(0)]
function M.update_by_id(id, pos)
  vim.validate("id", id, "number")
  local win = vim.api.nvim_get_current_win()
  if id ~= -1 then
    local buf = vim.api.nvim_win_get_buf(win)
    my.buf[buf].mcursor.update_by_id(id, pos)
  end

  local get_pos
  if type(pos) ~= "function" then
    pos = check_pos(pos)
    if pos == nil then
      return
    end
  else
    get_pos = pos
  end

  local cursor = vim.api.nvim_win_get_cursor(win)
  local new_pos = get_pos and check_pos(get_pos(cursor)) or pos --[[@as table]]
  if new_pos == nil or (new_pos[1] == cursor[1] and new_pos[2] == cursor[2]) then
    return
  end
  vim.api.nvim_win_set_cursor(win, new_pos)
end

--- @class my.win.cursor.update.Opts
--- @field mcursor? boolean|my.buf.mcursor.update.Opts default false
--- @field follow? boolean nil: follow vim.bo[buf].follow, false: force no follow, true: force no follow

--- @param callback fun(cursor: [integer, integer], id: integer): [integer, integer]
--- @param opts? my.win.cursor.update.Opts
function M.update(callback, opts)
  vim.validate("get_cursor", callback, "function")
  vim.validate("opts", opts, "table", true)
  opts = opts or {}
  vim.validate("mcursor", opts.mcursor, { "boolean", "table" }, true)
  local win = api.nvim_get_current_win()
  local buf = api.nvim_win_get_buf(win)
  api.nvim_win_set_cursor(win, callback(api.nvim_win_get_cursor(win), -1))
  local mode = api.nvim_get_mode().mode
  local follow = opts.follow
  local old_follow = vim.bo[buf].follow
  if opts.mcursor and my.buf.mcursor.exist() and (follow ~= nil and follow or old_follow or mode == "i") then
    my.buf[buf].mcursor.update(function(cursor, id)
      return callback(cursor, id)
    end, type(opts.mcursor) == "table" and opts.mcursor or {} --[[@as my.buf.mcursor.update.Opts]])
  end
  if follow ~= nil then
    vim.bo[buf].follow = old_follow
  end
end

--- @class my.win.cursor.each.Opts
--- @field start? [integer, integer]|integer default 1 [row(1), col(0)]
--- @field end_? [integer, integer]|integer default -1 [row(1), col(0)]
--- @field limit? integer default all
--- @field update? boolean default true
--- @field sort? fun(a: [integer, integer, integer], b: [integer, integer, integer]): boolean [row(1), col(0), id]

--- @param callback fun(cursor: [integer, integer], id: integer)
--- @param opts? my.win.cursor.each.Opts
function M.each(callback, opts)
  if vim.v.cascading then
    return
  end
  vim.validate("callback", callback, "function")
  vim.validate("opts", opts, "table", true)
  opts = opts or {}
  local cursor = api.nvim_win_get_cursor(0)
  callback(cursor, -1)
  my.buf.mcursor.each(function(...)
    callback(...)
  end, opts --[[@as my.buf.mcursor.each.Opts]])
end

--- @class my.win.cursor.get.Opts
--- @field mcursor? boolean|my.buf.mcursor.get.Opts default false

--- @param opts? my.win.cursor.get.Opts
--- @return [integer, integer, integer?], ...
function M.get(opts)
  vim.validate("opts", opts, "table", true)
  opts = opts or {}
  vim.validate("mcursor", opts.mcursor, { "boolean", "table" }, true)
  local win = vim.api.nvim_get_current_win()
  local cursor = vim.api.nvim_win_get_cursor(win)
  if opts.mcursor then
    local buf = vim.api.nvim_win_get_buf(win)
    local mcursors =
      my.buf[buf].mcursor.get(type(opts.mcursor) == "table" and opts.mcursor or {} --[[@as my.buf.mcursor.get.Opts]])
    if mcursors[1] and mcursors[1][3] then
      cursor[3] = -1
    end
    table.insert(mcursors, 1, cursor)
    return unpack(mcursors)
  end
  return cursor
end

--- @param id integer|nil nil or -1 for primary cursor
--- @return [integer, integer] [row(1), col(0)]
function M.get_by_id(id)
  vim.validate("id", id, "number", true)
  local win = vim.api.nvim_get_current_win()
  if not id or id == -1 then
    return vim.api.nvim_win_get_cursor(win)
  end
  local buf = vim.api.nvim_win_get_buf(win)
  return my.buf[buf].mcursor.get_by_id(id)
end

return M
