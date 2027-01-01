--- @class my.command
--- @field proxy my.command.proxy
local M = my.module.defer_require("my.command", {
  proxy = true,
})

--- @type table<string, true>
local proxys = {}

local enabled
local current_cmd_info

--- @return vim.api.keyset.cmd_ret|nil
local function get_cmd_info()
  local cmdtype = vim.fn.getcmdtype()
  local cmdline = cmdtype .. vim.fn.getcmdline()
  if cmdline == cmdtype then
    return
  end
  local ok, original_info = pcall(vim.api.nvim_parse_cmd, cmdline, {})

  if ok then
    if not proxys[original_info.cmd] then
      return
    end
    current_cmd_info = original_info
  else
    local info = vim.api.nvim_parse_cmd(cmdline:gsub("(%a+)", "MY%1", 1), {})
    if proxys[original_info.cmd] then
      current_cmd_info = info
    end
    return info
  end

  return vim.api.nvim_parse_cmd(cmdline:gsub("(%a+)", "MY%1", 1), {})
end

local function enable()
  if enabled then
    return
  end
  enabled = true
  local ns_id = vim.api.nvim_create_namespace("my.command")
  vim.api.nvim_create_autocmd("CmdlineEnter", {
    callback = function()
      vim.on_key(function(key)
        local input = vim.fn.keytrans(key)
        if input ~= "<CR>" then
          return
        end
        local cmd_info = get_cmd_info()
        if not cmd_info then
          return
        end
        vim.schedule(function()
          vim.api.nvim_cmd(cmd_info)
        end)
        vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<esc>", true, false, true), "t", true)
        return ""
      end, ns_id)
    end,
  })
  vim.api.nvim_create_autocmd("CmdlineLeave", {
    callback = function()
      vim.on_key(nil, ns_id)
    end,
  })
end

local BUILTIN_COMMAND = 0
local USER_COMMAND = 1
local VIRTUAL_COMMAND = 2

--- @param name string
--- @return -1|0|1|2
local function get_cmd_type(name)
  if name:find("^%u") then
    return USER_COMMAND
  end
  if vim.fn.exists(":" .. name) == 2 then
    return BUILTIN_COMMAND
  else
    return VIRTUAL_COMMAND
  end
end

--- @param scope integer
--- @param name string
--- @param cmd string|fun(args: vim.api.keyset.create_user_command.command_args, cmd_info?: vim.api.keyset.cmd_ret)
--- @param opts? vim.api.keyset.user_command
local function create(scope, name, cmd, opts)
  vim.validate("name", name, "string")
  vim.validate("cmd", cmd, { "string", "function" })
  vim.validate("opts", opts, "table", true)

  if not name:match("^%a+$") then
    error(string.format("Invalid command name: '%s'", name))
    return
  end
  local create_user_command = scope == -1 and vim.api.nvim_create_user_command
    or function(...)
      vim.api.nvim_buf_create_user_command(scope, ...)
    end
  local cmd_type = get_cmd_type(name)
  if cmd_type == USER_COMMAND then
    create_user_command(name, cmd, opts or {})
    return
  end
  if not enabled then
    enable()
  end
  if cmd_type == BUILTIN_COMMAND then
    if type(cmd) == "function" then
      local _cmd = cmd
      cmd = function(ev)
        local cmd_info = current_cmd_info and vim.deepcopy(current_cmd_info)
        current_cmd_info = nil
        _cmd(ev, cmd_info)
      end
    end
    create_user_command("MY" .. name, cmd, opts or {})
    proxys[name] = true
    return
  end
  if cmd_type == VIRTUAL_COMMAND then
    create_user_command("MY" .. name, cmd, opts or {})
  end
end

--- @param name string
--- @param cmd string|fun(args: vim.api.keyset.create_user_command.command_args)
--- @param opts? vim.api.keyset.user_command
function M.create(name, cmd, opts)
  create(-1, name, cmd, opts)
end

--- @param scope integer
--- @param name string
local function del(scope, name)
  vim.validate("name", name, "string")
  local cmd_type = get_cmd_type(name)
  local del_user_command = scope == -1 and vim.api.nvim_del_user_command
    or function(_)
      vim.api.nvim_buf_del_user_command(scope, _)
    end
  if cmd_type == USER_COMMAND then
    del_user_command(name)
    return
  end
  if cmd_type == BUILTIN_COMMAND then
    proxys[name] = nil
    del_user_command("MY" .. name)
    return
  end
  if cmd_type == VIRTUAL_COMMAND then
    del_user_command("MY" .. name)
  end
end

--- @param name string
function M.del(name)
  del(-1, name)
end

--- @param buf integer
--- @param name string
--- @param cmd string|fun(args: vim.api.keyset.create_user_command.command_args)
--- @param opts? vim.api.keyset.user_command
function M.buf_create(buf, name, cmd, opts)
  create(buf, name, cmd, opts)
end

--- @param buf integer
--- @param name string
function M.buf_del(buf, name)
  del(buf, name)
end

return M
