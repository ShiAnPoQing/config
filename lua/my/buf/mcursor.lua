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
local function get_mcursor_ns()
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
  return #vim.api.nvim_buf_get_extmarks(vim.api.nvim_get_current_buf(), get_mcursor_ns(), 0, -1, { limit = 1 }) > 0
end

--- @class my.buf.mcursor.get.Opts
--- @field start? [integer, integer]|integer default 1
--- @field end_? [integer, integer]|integer default -1
--- @field limit? integer
--- @field filter? fun(cursor: [integer, integer], id: integer): boolean|nil
--- @field id? boolean default false

--- @param opts? my.buf.mcursor.get.Opts
--- @return [integer, integer, integer?][]
function M.get(opts)
  vim.validate("opts", opts, "table", true)
  opts = opts or {}
  local start, end_ = normalize_range(opts.start, opts.end_)
  local need_id = opts.id == true
  local filter = opts.filter
  vim.validate("filter", filter, "function", true)
  local buf = vim.api.nvim_get_current_buf()
  local cursors = {}
  local extmarks = vim.api.nvim_buf_get_extmarks(buf, get_mcursor_ns(), start, end_, { limit = opts.limit })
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
--- @return [integer, integer]
function M.get_by_id(id)
  vim.validate("id", id, "number")
  local buf = vim.api.nvim_get_current_buf()
  local cursor = vim.api.nvim_buf_get_extmark_by_id(buf, get_mcursor_ns(), id, {})
  return { cursor[2] + 1, cursor[3] }
end

--- @class my.buf.mcursor.set.Opts
--- @param pos [integer, integer]
function M.set(pos)
  local is_valid = type(pos) == "table" and type(pos[1]) == "number" and type(pos[2]) == "number"
  if not is_valid then
    error("pos must be [integer, integer]", 2)
  end
  local buf = vim.api.nvim_get_current_buf()
  vim.api.nvim_buf_set_extmark(buf, get_mcursor_ns(), pos[1] - 1, pos[2], {})
end

--- @class my.buf.mcursor.del.Opts
--- @field start? [integer, integer]|integer default 1
--- @field end_? [integer, integer]|integer default -1
--- @field limit? integer
--- @field filter? fun(cursor: [integer, integer], id: integer): boolean|nil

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
  local ns = get_mcursor_ns()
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
  vim.api.nvim_buf_del_extmark(vim.api.nvim_get_current_buf(), get_mcursor_ns(), id)
end

--- @param callback fun(cursor: [integer, integer], id: integer): [integer, integer]|nil (1,0)-indexed
function M.update(callback)
  vim.validate("callback", callback, "function")
  local buf = vim.api.nvim_get_current_buf()
  if not M.exist() then
    return
  end
  local ns = get_mcursor_ns()
  local extmarks = vim.api.nvim_buf_get_extmarks(buf, ns, 0, -1)
  vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
  for _, extmark in ipairs(extmarks) do
    local cursor = callback(to_cursor(extmark), extmark[1])
    if type(cursor) == "table" then
      vim.api.nvim_buf_set_extmark(buf, ns, cursor[1] - 1, cursor[2], {})
    end
  end
end

--- @param callback fun(cursor: [integer, integer])
function M.each(callback)
  vim.validate("callback", callback, "function")
  local ns = M.ns
  if not M.exist() then
    return
  end
  local extmarks = vim.api.nvim_buf_get_extmarks(vim.api.nvim_get_current_buf(), ns, 0, -1)
  for _, extmark in ipairs(extmarks) do
    callback(to_cursor(extmark))
  end
end

return M
