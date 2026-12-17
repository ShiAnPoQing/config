--- @class my._buf.mcursor
--- @field ns integer
--- @field exist fun(): boolean
--- @field update fun(callback: fun(cursor: vim.api.keyset.get_extmark_item): [integer, integer]|nil)

--- @class my.buf.mcursor
--- @field ns integer
local M = setmetatable({}, {
  __index = function(_, k)
    if k == "ns" then
      return vim.api.nvim_create_namespace("nvim.multicursor")
    end
  end,
})

--- @param buf integer
--- @return boolean
function M.exist(buf)
  vim.validate("buf", buf, "number")
  return #vim.api.nvim_buf_get_extmarks(buf, M.ns, 0, -1, { limit = 1 }) > 0
end

--- @param buf integer
--- @param callback fun(cursor: [integer, integer], id: integer): [integer, integer]|nil (1,0)-indexed
function M.update(buf, callback)
  vim.validate("buf", buf, "number")
  vim.validate("callback", callback, "function")
  local ns = M.ns
  if not M.exist(buf) then
    return
  end
  local cursors = vim.api.nvim_buf_get_extmarks(buf, ns, 0, -1)
  vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
  for _, cursor in ipairs(cursors) do
    local new_cursor = callback({ cursor[2] + 1, cursor[3] }, cursor[1])
    if type(new_cursor) == "table" then
      vim.api.nvim_buf_set_extmark(buf, ns, new_cursor[1] - 1, new_cursor[2], {})
    end
  end
end

--- @param buf integer
--- @param callback fun(cursor: [integer, integer])
function M.each(buf, callback)
  vim.validate("buf", buf, "number")
  vim.validate("callback", callback, "function")
  local ns = M.ns
  if not M.exist(buf) then
    return
  end
  local cursors = vim.api.nvim_buf_get_extmarks(buf, ns, 0, -1)
  for _, cursor in ipairs(cursors) do
    callback({ cursor[2] + 1, cursor[3] })
  end
end

return M
