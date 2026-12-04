--- @class my.command.proxy
local M = {}

local enabled

--- @return vim.api.keyset.cmd|nil
local function get_cmd_info()
  local cmdline = vim.fn.getcmdline()
  cmdline = vim.fn.getcmdtype() .. cmdline
  if cmdline == "" then
    return
  end
  local _, info = pcall(vim.api.nvim_parse_cmd, cmdline, {})
  return info
end

local function exec_proxy_cmd(proxy, cmd_info)
  if not proxy then
    return
  end
  proxy.cmd(cmd_info)
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<esc>", true, false, true), "t", true)
  return ""
end

--- @param cmd_info vim.api.keyset.cmd
--- @return string|nil
local function exec_scope_proxy_cmd(cmd_info)
  local name = cmd_info.cmd
  local buf = vim.api.nvim_get_current_buf()
  local win = vim.api.nvim_get_current_win()
  local proxy
  if my.b[buf] then
    proxy = my.b[buf][name]
    if proxy then
      goto found
    end
  end
  if my.w[win] then
    proxy = my.w[win][name]
    if proxy then
      goto found
    end
  end
  proxy = my.g[name]
  ::found::
  return exec_proxy_cmd(proxy, cmd_info)
end

local function enable()
  if enabled then
    return
  end
  enabled = true
  local ns_id = vim.api.nvim_create_namespace("my.command.proxy")
  vim.api.nvim_create_autocmd("CmdlineEnter", {
    callback = function()
      vim.on_key(function(key)
        local input = vim.fn.keytrans(key)
        if input == "<CR>" then
          local cmd_info = get_cmd_info()
          if not cmd_info then
            return
          end
          return exec_scope_proxy_cmd(cmd_info)
        end
      end, ns_id)
    end,
  })
  vim.api.nvim_create_autocmd("CmdlineLeave", {
    callback = function()
      vim.on_key(nil, ns_id)
    end,
  })
end

--- @class my.command.proxy.Opts
--- @field win? integer 0 for current win
--- @field buf? integer 0 for current buf

--- @param name string
--- @param cmd string|fun(cmd: vim.api.keyset.cmd)
--- @param opts? my.command.proxy.Opts
function M.create(name, cmd, opts)
  vim.validate("name", name, "string")
  vim.validate("cmd", cmd, { "string", "function" })
  vim.validate("opts", opts, "table", true)
  opts = opts or {}
  if opts.win and opts.buf then
    vim.notify("my.command.proxy: win and buf cannot be specified simultaneously", vim.log.levels.ERROR)
    return
  end
  local data = { cmd = cmd }
  if opts.win then
    my.w[opts.win][name] = data
  elseif opts.buf then
    my.b[opts.buf][name] = data
  else
    my.g[name] = data
  end
  enable()
end

--- @param name string
function M.del(name)
  vim.validate("name", name, "string")
end

return M
