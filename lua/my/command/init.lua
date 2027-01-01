--[[
MOTIVATION: neovim `:command` philosophy does not align with my own personal philosophy, Purely a matter of personal preference.
            I would like commands to be consistent—making no distinction between "built-in" and "custom"—and fully modifiable.

NOTE: This is not supported in Neovim—an unavoidable chasm, an insurmountable limitation.
      It is fundamentally impossible to truly define a command that cannot be defined; 
      one must instead take a detour—using `autocmd` combined with `on_key`
      The only guarantee is that every virtual command has an actual command alias that begins with `MY`.
      I can only be a despicable outsider.

EXPECT:
  1. Users should be able to define custom commands that begin with a lowercase letter.
    1. Define custom commands that begin with a lowercase letter (this is explicitly discouraged in Neovim, as such names are reserved for future built-in commands).
       EXAMPLE: `:ledit`: Used for editing files within the `windows` scope.
       EXAMPLE: `:tedit`: Used for editing files within the `tabpage` scope.
       EXAMPLE: `:th`: Used to open the `help` window in a new tabpage
       ...

    2. Redefine built-in commands to optimize their functionality
       EXAMPLE: `:0ls`  List buffers, activate a specific window, assign a jump label to each line, and enable rapid switching between buffers.
       EXAMPLE: `:pwd!` Display a more detailed view of the working directory; it should provide more information than `:verb pwd`.
       EXAMPLE: `"r:pwd` Quickly write output to the `r` register
       ...

    NOTE: Of course, the functionality mentioned above could easily be defined as a separate `user_command` (starting with a capital letter), but that would feel quite disjointed.
  2. User command just like `nvim_create_user_command`

LIMITS:
  1. It will affect built-in commands executed via `feedkeys` (`feedkeys(":command<Cr>")`).
      Must manually disable the `proxy` before execution.
  2. No completion, since it’s a proxy command, it’s inherently not well-supported by the command line—meaning.
      It requires support from a corresponding completion system; naturally, such a system isn't readily available, so I’ll have to build it myself.
  3. Limited programming skills
  ...
--]]
--- @class my.command
local M = my.module.defer_require("my.command", {})
local COMMAND_PREFIX = "MY"
local BUILTIN_COMMAND = 0
local USER_COMMAND = 1
local VIRTUAL_COMMAND = 2

local enabled
local current_cmd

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

--- @param name string
--- @return boolean
local function has_global_command(name)
  return vim.api.nvim_get_commands()[name] ~= nil
end

--- @param buf integer
--- @param name string
--- @return boolean
local function has_buf_command(buf, name)
  return vim.api.nvim_buf_get_commands(buf)[name] ~= nil
end

--- @param scope false|integer
--- @param name string
local function has_command(scope, name)
  if not scope then
    return has_global_command(name)
  end
  return has_global_command(name) or has_buf_command(scope, name)
end

--- @param cmdline string
--- @return string
local function get_proxy_cmd(cmdline)
  cmdline = cmdline:gsub("(%a+)", COMMAND_PREFIX .. "%1", 1)
  return cmdline
end

--- @param cmdline string
--- @return boolean
local function is_user_command(cmdline)
  if type(cmdline) ~= "string" or cmdline == "" then
    return false
  end
  local first = cmdline:match("%a")
  return first ~= nil and first:match("%u") ~= nil
end

--- `:h nvim_parse_cmd`
--- 不存在命令报错
--- 与命令签名不符报错
--- 不检查命令参数有效性

--- @return string|nil
local function get_cmd()
  local cmdtype = vim.fn.getcmdtype()
  if vim.list_contains({ "/", "?" }, cmdtype) then
    return
  end
  local cmdline = cmdtype .. vim.fn.getcmdline()
  if cmdline == cmdtype then
    return
  end
  if is_user_command(cmdline) then
    return
  end
  local cmd_name = vim.fn.fullcommand(cmdline)
  if cmd_name == "" then
    if vim.fn.fullcommand(get_proxy_cmd(cmdline)) == "" then
      return
    end
    return cmdline
  end
  if not cmd_name:match("%w+") then
    return
  end
  if not has_command(vim.api.nvim_get_current_buf(), COMMAND_PREFIX .. cmd_name) then
    return
  end
  return cmdline
end

--- @return integer
local function get_ns_id()
  return vim.api.nvim_create_namespace("my.command.proxy")
end

--- @param ns integer
local function listen_cmdline(ns)
  vim.on_key(function(key)
    local input = vim.fn.keytrans(key)
    if input ~= "<CR>" then
      return
    end
    local cmd = get_cmd()
    if not cmd then
      return
    end
    current_cmd = get_proxy_cmd(cmd)
    vim.fn.setcmdline(current_cmd:sub(2))
  end, ns)
end

local function enable_proxy()
  local ns = get_ns_id()
  local mode = vim.api.nvim_get_mode().mode
  local group = vim.api.nvim_create_augroup("my.command.proxy", { clear = true })
  if mode == "c" then
    listen_cmdline(ns)
  else
    vim.api.nvim_create_autocmd("CmdlineEnter", {
      group = group,
      callback = function()
        listen_cmdline(ns)
      end,
    })
  end
  vim.api.nvim_create_autocmd("CmdlineLeave", {
    group = group,
    callback = function()
      vim.on_key(nil, ns)
    end,
  })
end

local function disable_proxy()
  local ns = get_ns_id()
  vim.on_key(nil, ns)
  vim.api.nvim_del_augroup_by_name("my.command.proxy")
end

--- @param scope integer|false
--- @param name string
--- @param cmd string|fun(args: my.command.create.command_args)
--- @param opts? vim.api.keyset.user_command
local function create(scope, name, cmd, opts)
  vim.validate("name", name, "string")
  vim.validate("cmd", cmd, { "string", "function" })
  vim.validate("opts", opts, "table", true)
  opts = opts or {}
  if not name:match("^%a+$") then
    error(string.format("Invalid command name: '%s'", name))
    return
  end
  local create_user_command = scope == false and vim.api.nvim_create_user_command
    or function(...)
      vim.api.nvim_buf_create_user_command(scope --[[@as integer]], ...)
    end
  local cmd_type = get_cmd_type(name)
  if cmd_type == USER_COMMAND then
    create_user_command(name, cmd, opts)
    return
  end
  M.enable(true)
  if cmd_type == BUILTIN_COMMAND then
    if type(cmd) == "function" then
      local _cmd = cmd
      cmd = function(ev)
        local origin_cmd = current_cmd:gsub("MY", "")
        ev.cmd = current_cmd
        ev.origin_cmd = origin_cmd
        ev.origin_name = ev.name:gsub("MY", "")
        current_cmd = nil
        _cmd(ev)
        vim.fn.histdel(":", -1)
        vim.fn.histadd(":", origin_cmd:sub(2))
      end
    end
    create_user_command(COMMAND_PREFIX .. name, cmd, opts)
    return
  end
  if cmd_type == VIRTUAL_COMMAND then
    create_user_command(COMMAND_PREFIX .. name, cmd, opts or {})
  end
end

--- @param scope integer|false
--- @param name string
local function del(scope, name)
  vim.validate("name", name, "string")
  local cmd_type = get_cmd_type(name)
  local del_user_command = scope == false and vim.api.nvim_del_user_command
    or function(_)
      vim.api.nvim_buf_del_user_command(scope --[[@as integer]], _)
    end
  if cmd_type == USER_COMMAND then
    del_user_command(name)
    return
  end
  if cmd_type == BUILTIN_COMMAND then
    del_user_command(COMMAND_PREFIX .. name)
    return
  end
  if cmd_type == VIRTUAL_COMMAND then
    del_user_command(COMMAND_PREFIX .. name)
  end
end

--- @param enable? boolean nil|true enable, false disable
function M.enable(enable)
  vim.validate("enable", enable, "boolean", true)
  enable = enable ~= false
  if enable == enabled then
    return
  end
  enabled = enable
  if enabled then
    enable_proxy()
    return
  end
  disable_proxy()
end

--- @return boolean
function M.is_enabled()
  return true
end

--- @param name string
--- @param cmd string|fun(args: my.command.create.command_args)
--- @param opts? vim.api.keyset.user_command
function M.create(name, cmd, opts)
  create(false, name, cmd, opts)
end

--- @param name string
function M.del(name)
  del(false, name)
end

--- @param name string
--- @return vim.api.keyset.command_info|nil
--- @overload fun(): table<string, vim.api.keyset.command_info>
function M.get(name)
  vim.validate("name", name, "string", true)
  local cmds = vim.api.nvim_get_commands()
  if not name then
    return cmds
  end
  local target = cmds[name]
  if target then
    return target
  end
  return cmds[COMMAND_PREFIX .. name]
end

--- @param buf integer
--- @param name string
--- @param cmd string|fun(args: my.command.create.command_args)
--- @param opts? vim.api.keyset.user_command
function M.buf_create(buf, name, cmd, opts)
  create(buf, name, cmd, opts)
end

--- @param buf integer
--- @param name string
function M.buf_del(buf, name)
  del(buf, name)
end

--- @param buf integer
--- @param name string
--- @return vim.api.keyset.command_info|nil
--- @overload fun(buf: integer): table<string, vim.api.keyset.command_info>
function M.buf_get(buf, name)
  vim.validate("name", name, "string", true)
  local cmds = vim.api.nvim_buf_get_commands(buf)
  if not name then
    return cmds
  end
  local target = cmds[name]
  if target then
    return target
  end
  return cmds[COMMAND_PREFIX .. name]
end

return M
