--- @class my.cmdwin
local M = {}

--- @alias my.cmdwin.Type ":"|"/"|"?"

--- @type table<string, boolean>
local cmdwin_types = { [":"] = true, ["/"] = true, ["?"] = true }

--- @return integer[]
function M.get()
  return require("vim._core.cmdwin").wins()
end

--- 当 cmdwin 存在但不在当前标签页中
--- `g:` `g?` `g/` 会自动关闭 cmdwin, 并在当前标签页打开
--- @param type? my.cmdwin.Type
function M.open(type)
  type = type or ":"
  assert(cmdwin_types[type], "cmdwin: unknown type: " .. tostring(type))
  local count = vim.v.count
  if count > 1 and type == ":" then
    vim.cmd("exmode")
    return
  end
  local ok = pcall(vim.cmd --[[@as fun()]], string.format("normal! q%s", type))
  if not ok then
    vim.notify(string.format("cmdwin [%s] is already open", type))
  end
end

--- @class my.cmdwin.close.Opts
--- @field tab? integer defualt nil, 0 for current tabpage, close if tab has cmdwin, default
--- @field type? my.cmdwin.Type default nil, close if cmdwin type matched

--- @param opts? my.cmdwin.close.Opts
function M.close(opts)
  vim.validate("opts", opts, "table", true)
  opts = opts or {}
  vim.validate("tab", opts.tab, "number", true)
  local tab = opts.tab == 0 and vim.api.nvim_get_current_tabpage() or opts.tab
  local type = opts.type == "string" and { type } or opts.type
  local wins = M.get()
  local filters = {}

  if tab then
    table.insert(filters, function(win)
      return vim.api.nvim_win_get_tabpage(win) == tab
    end)
  end

  if type then
    table.insert(filters, function(win)
      return vim.api.nvim_win_call(win, function()
        return vim.fn.getcmdwintype() == type
      end)
    end)
  end

  for _, win in ipairs(wins) do
    local filter = true
    for _, cb in ipairs(filters) do
      if not cb(win) then
        filter = false
        break
      end
    end
    if filter then
      vim.api.nvim_win_close(win, true)
    end
  end
end

--- @param cmdwin_type my.cmdwin.Type
function M.toggle(cmdwin_type)
  local current_cmdwin_type = vim.fn.getcmdwintype()
  if current_cmdwin_type == "" then
    M.open(cmdwin_type)
    return
  end

  local switch
  local ctab = vim.api.nvim_get_current_tabpage()
  for _, win in ipairs(M.get()) do
    if vim.api.nvim_win_get_tabpage(win) ~= ctab then
      goto continue
    end
    if switch ~= nil then
      goto close
    end
    if current_cmdwin_type ~= cmdwin_type then
      switch = true
    else
      switch = false
    end
    ::close::
    vim.api.nvim_win_close(win, true)
    ::continue::
  end

  if switch ~= false then
    M.open(cmdwin_type)
    return
  end
end

local cmdwin_types_order = { ":", "/", "?" }

--- @param dir integer
function M.switch(dir)
  local type = vim.fn.getcmdwintype()
  if not vim.list_contains(cmdwin_types_order, type) then
    return
  end
  local index
  for i, v in ipairs(cmdwin_types_order) do
    if v == type then
      index = i
      break
    end
  end
  if dir > 0 then
    index = index == #cmdwin_types_order and 1 or index + 1
  elseif dir < 0 then
    index = index == 1 and #cmdwin_types_order or index - 1
  end
  my.cmdwin.toggle(cmdwin_types_order[index])
end

return M
