--- @class my.buf.mcursor
--- @field ns integer
local M = setmetatable({}, {
  __index = function(_, k)
    if k == "ns" then
      return vim.api.nvim_create_namespace("nvim.multicursor")
    end
  end,
})

--- @return boolean
function M.exist()
  return #vim.api.nvim_buf_get_extmarks(vim.api.nvim_get_current_buf(), M.ns, 0, -1, { limit = 1 }) > 0
end

--- @param callback fun(cursor: [integer, integer], id: integer): [integer, integer]|nil (1,0)-indexed
function M.update(callback)
  vim.validate("callback", callback, "function")
  local ns = M.ns
  local buf = vim.api.nvim_get_current_buf()
  if not M.exist() then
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

--- @param callback fun(cursor: [integer, integer])
function M.each(callback)
  vim.validate("callback", callback, "function")
  local ns = M.ns
  if not M.exist() then
    return
  end
  local cursors = vim.api.nvim_buf_get_extmarks(vim.api.nvim_get_current_buf(), ns, 0, -1)
  for _, cursor in ipairs(cursors) do
    callback({ cursor[2] + 1, cursor[3] })
  end
end

return M
