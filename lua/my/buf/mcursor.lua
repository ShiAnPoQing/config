--- @class my.buf.mcursor
--- @field ns integer
local M = setmetatable({}, {
  __index = function(_, k)
    if k == "ns" then
      return vim.api.nvim_create_namespace("nvim.multicursor")
    end
  end,
})

--- @return integer
local function mcursor_ns()
  return vim.api.nvim_create_namespace("nvim.multicursor")
end

--- @param extmark [integer, integer]
local function to_cursor(extmark)
  return { extmark[2] + 1, extmark[3] }
end

--- @param start [integer, integer]|integer
--- @param end_ [integer, integer]|integer
--- @return [integer, integer]|integer, [integer, integer]|integer
local function normalize_range(start, end_)
  start = start or 1
  end_ = end_ or -1
  if type(start) == "number" and start > 0 then
    start = start - 1
  elseif type(start) == "table" and type(start[1]) == "number" and start[1] > 0 then
    start[1] = start[1] - 1
  end
  if type(end_) == "number" and end_ > 0 then
    end_ = end_ - 1
  elseif type(end_) == "table" and type(end_[1]) == "number" and end_[1] > 0 then
    end_[1] = end_[1] - 1
  end
  return start, end_
end

--- @return boolean
function M.exist()
  return #vim.api.nvim_buf_get_extmarks(vim.api.nvim_get_current_buf(), mcursor_ns(), 0, -1, { limit = 1 }) > 0
end

--- @class my.buf.mcursor.get.Opts
--- @field start? [integer, integer]|integer default 1 [row(1), col(0)]
--- @field end_? [integer, integer]|integer default -1 [row(1), col(0)]
--- @field limit? integer default nil
--- @field filter? fun(cursor: [integer, integer], id: integer): boolean|nil default nil, [row(1), col(0)]
--- @field id? boolean default nil

--- @param opts? my.buf.mcursor.get.Opts
--- @return [integer, integer, integer?][] [row(1), col(0), id?]
function M.get(opts)
  vim.validate("opts", opts, "table", true)
  opts = opts or {}
  local start, end_ = normalize_range(opts.start, opts.end_)
  local need_id = opts.id == true
  local filter = opts.filter
  vim.validate("filter", filter, "function", true)
  local buf = vim.api.nvim_get_current_buf()
  local cursors = {}
  local extmarks = vim.api.nvim_buf_get_extmarks(buf, mcursor_ns(), start, end_, { limit = opts.limit })
  local collect = not need_id and function(cursor)
    table.insert(cursors, cursor)
  end or function(cursor, id)
    cursor[3] = id
    table.insert(cursors, cursor)
  end
  local filter_func = filter and function(cursor, id)
    return filter(cursor, id)
  end or function()
    return true
  end
  for _, extmark in ipairs(extmarks) do
    local cursor = to_cursor(extmark)
    local id = extmark[1]
    if filter_func(cursor, id) == true then
      collect(cursor, id)
    end
  end

  return cursors
end

--- @param id integer
--- @return [integer, integer] [row(1), col(0)]
function M.get_by_id(id)
  vim.validate("id", id, "number")
  local buf = vim.api.nvim_get_current_buf()
  local extmark = vim.api.nvim_buf_get_extmark_by_id(buf, mcursor_ns(), id, {})
  return { extmark[1] + 1, extmark[2] }
end

--- @class my.buf.mcursor.add.Opts
--- @param pos [integer, integer] [row(1), col(0)]
function M.add(pos)
  local is_valid = type(pos) == "table" and type(pos[1]) == "number" and type(pos[2]) == "number"
  if not is_valid then
    error("pos must be [integer, integer]", 2)
  end
  local buf = vim.api.nvim_get_current_buf()
  vim.api.nvim_buf_set_extmark(buf, mcursor_ns(), pos[1] - 1, pos[2], {})
end

--- @class my.buf.mcursor.del.Opts
--- @field start? [integer, integer]|integer default 1 [row(1), col(0)]
--- @field end_? [integer, integer]|integer default -1 [row(1), col(0)]
--- @field limit? integer default nil
--- @field filter? fun(cursor: [integer, integer], id: integer): boolean|nil default nil, [row(1), col(0)]

--- @param opts? my.buf.mcursor.del.Opts
function M.del(opts)
  vim.validate("opts", opts, "table", true)
  opts = opts or {}
  local start, end_ = normalize_range(opts.start, opts.end_)
  local buf = vim.api.nvim_get_current_buf()
  local limit = opts.limit
  local filter = opts.filter
  vim.validate("limit", limit, "number", true)
  vim.validate("filter", filter, "function", true)
  local ns = mcursor_ns()
  if not limit and not filter and type(start) == "number" and type(end_) == "number" then
    vim.api.nvim_buf_clear_namespace(buf, ns, start, end_)
  end
  local filter_func = filter and function(extmark)
    return filter(to_cursor(extmark), extmark[1])
  end or function()
    return true
  end
  local extmarks = vim.api.nvim_buf_get_extmarks(buf, ns, start, end_, { limit = limit })
  for _, extmark in ipairs(extmarks) do
    if filter_func(extmark) == true then
      vim.api.nvim_buf_del_extmark(buf, ns, extmark[1])
    end
  end
end

--- @param id integer
function M.del_by_id(id)
  vim.api.nvim_buf_del_extmark(vim.api.nvim_get_current_buf(), mcursor_ns(), id)
end

--- @class my.buf.mcursor.update.Opts
--- @field start? [integer, integer]|integer default 1 [row(1), col(0)]
--- @field end_? [integer, integer]|integer default -1 [row(1), col(0)]
--- @field limit? integer default nil

--- @param callback fun(cursor: [integer, integer], id: integer): nil|{}|[integer, integer] [row(1), col(0)]
--- @param opts? my.buf.mcursor.update.Opts
function M.update(callback, opts)
  vim.validate("callback", callback, "function")
  vim.validate("opts", opts, "table", true)
  opts = opts or {}
  local buf = vim.api.nvim_get_current_buf()
  if not M.exist() then
    return
  end
  local start, end_ = normalize_range(opts.start, opts.end_)
  local ns = mcursor_ns()
  local extmarks = vim.api.nvim_buf_get_extmarks(buf, ns, start, end_, { limit = opts.limit })
  for _, extmark in ipairs(extmarks) do
    local id = extmark[1]
    local cursor = callback(to_cursor(extmark), id)
    if type(cursor) == "table" and type(cursor[1]) == "number" and type(cursor[2]) == "number" then
      if cursor[1] - 1 == extmark[1] and cursor[2] == extmark[2] then
        goto continue
      end
      vim.api.nvim_buf_set_extmark(buf, ns, cursor[1] - 1, cursor[2], { id = id, ui_watched = true })
    end
    ::continue::
  end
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

--- @param id integer
--- @param pos nil|{}|[integer, integer]|fun(cursor: [integer, integer]): nil|{}|[integer, integer] nil for nothing to do, {} for del multicursor, [row(1), col(0)]
function M.update_by_id(id, pos)
  vim.validate("id", id, "number")
  local get_pos
  if type(pos) ~= "function" then
    pos = check_pos(pos)
    if pos == nil then
      return
    end
  else
    get_pos = pos
  end

  local ns = mcursor_ns()
  local buf = vim.api.nvim_get_current_buf()
  local extmark = vim.api.nvim_buf_get_extmark_by_id(buf, ns, id)
  if #extmark == 0 then
    return
  end

  local new_pos = get_pos and check_pos(get_pos({ extmark[1] + 1, extmark[2] })) or pos
  if new_pos == nil or (new_pos[1] - 1 == extmark[1] and new_pos[2] == extmark[2]) then
    return
  end
  vim.api.nvim_buf_set_extmark(buf, ns, new_pos[1] - 1, new_pos[2], { id = id, ui_watched = true })
end

--- @class my.buf.mcursor.each.Opts
--- @field start? [integer, integer]|integer default 1 [row(1), col(0)]
--- @field end_? [integer, integer]|integer default -1 [row(1), col(0)]
--- @field limit? integer default nil
--- @field update? boolean default true
--- @field sort? fun(a: [integer, integer, integer], b: [integer, integer, integer]): boolean [row(1), col(0), id]

--- @param callback fun(cursor: [integer, integer], id: integer) [row(1), col(0)]
--- @param opts? my.buf.mcursor.each.Opts
function M.each(callback, opts)
  vim.validate("callback", callback, "function")
  vim.validate("opts", opts, "table", true)
  opts = opts or {}
  local ns = M.ns
  if not M.exist() then
    return
  end
  local sort = type(opts.sort) == "function" and opts.sort
  local start, end_ = normalize_range(opts.start, opts.end_)
  local update = opts.update ~= false
  local buf = vim.api.nvim_get_current_buf()
  local extmarks = vim.api.nvim_buf_get_extmarks(buf, ns, start, end_, { limit = opts.limit })

  if sort then
    table.sort(extmarks, function(a, b)
      return sort({ a[2] + 1, a[3], a[1] }, { b[2] + 1, b[3], b[1] })
    end)
  end

  if not update then
    for _, extmark in ipairs(extmarks) do
      callback(to_cursor(extmark), extmark[1])
    end
    return
  end

  --- @param idx integer
  local function iter(idx)
    local extmark = extmarks[idx]
    if not extmark then
      return
    end
    local id = extmark[1]
    if idx ~= 1 then
      extmark = vim.api.nvim_buf_get_extmark_by_id(buf, ns, id)
      table.insert(extmark, 1, id)
    end
    if #extmark ~= 0 then
      callback(to_cursor(extmark), id)
    end
    iter(idx + 1)
  end

  iter(1)
end

return M
