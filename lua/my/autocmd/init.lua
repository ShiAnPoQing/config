--- @class my.autocmd
local M = {}

--- @alias my.autocmd.Events vim.api.keyset.events
--- | 'MyModeEnter'
--- | 'MyModeEnter:io'
--- | 'MyModeEnter:co'

--- @param event my.autocmd.Events|my.autocmd.Events[]
--- @param opts? vim.api.keyset.create_autocmd
function M.create(event, opts)
  vim.validate("event", event, { "string", "table" })
  vim.validate("opts", opts, "table", true)
  event = type(event) == "string" and { event } or event --[[@as table<string>]]
  opts = opts or {}
  for _, e in ipairs(event) do
    if vim.startswith(e, "MyModeEnter") then
      opts.pattern = e
      vim.api.nvim_create_autocmd("User", opts)
    else
      vim.api.nvim_create_autocmd(e, opts)
    end
  end
end

return M
