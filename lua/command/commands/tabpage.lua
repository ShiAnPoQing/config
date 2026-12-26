--- :tabnew #
--- :tabnew #{buf}
my.command.create("Tabb", function(args)
  local name = args.args
  if vim.startswith(name, "#") and name:sub(2) == "" or tonumber(name:sub(2)) ~= nil then
    vim.cmd("tabnew" .. name)
    return
  end
  local buf = vim.fn.bufnr(name)
  if buf ~= -1 then
    vim.cmd("tabnew #" .. buf)
  end
end, {
  nargs = 1,
  complete = function()
    local items = {}
    local cwd = vim.fn.getcwd()
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      local listed = vim.api.nvim_get_option_value("buflisted", { buf = buf })
      if listed then
        local name = vim.api.nvim_buf_get_name(buf)
        table.insert(items, vim.fs.relpath(cwd, name))
      end
    end
    return items
  end,
})
