--- @class my.ns
--- @field [string] integer
--- @field [integer] string

local M = setmetatable({}, {
  __index = function(t, k)
    local v
    if type(k) == "string" then
      v = vim.api.nvim_create_namespace(k)
    elseif type(k) == "number" then
      for name, id in pairs(vim.api.nvim_get_namespaces()) do
        if id == k then
          v = name
          break
        end
      end
    end
    if v ~= nil then
      rawset(t, k, v)
    end
    return v
  end,
})

return M
