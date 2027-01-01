--[[
目的：实现自定义 option，
目前：只实现了对 neovim 原生 option 拙劣的模仿，直到完全理解原生 option 的逻辑行为

local to buffer:
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
{scope=nil}                               vim.o                             :set           set global value                  *set {current buf} local value*

{scope="global"}                          vim.go                            :setglobal     *set global value*

{scope="global", buf=buf}                 error

{scope="local"} = {scope="local", buf=0}  vim.bo[0]                         :setlocal                                        *set {current buf} local value*
{scope="local", buf=buf}                  vim.bo[{buf}]                     :setlocal                                        *set {buf} local value(vim.bo[{buf}])*
{scope=nil, buf=buf}                      vim.bo[{buf}]                     :setlocal                                        *set {buf} local value(vim.bo[{buf}])*
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
global or local to buffer:
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
{scope=nil}                               vim.o                             :set           set global value                  *remove {current buf} local value*

{scope="global"}                          vim.go                            :setglobal     *set global value*

{scope="global", buf=buf}                 error

{scope="local"} = {scope="local", buf=0}  vim.bo[0]                         :setlocal                                        *set {current buf} local value*
{scope="local", buf=buf}                  vim.bo[{buf}]                     :setlocal                                        *set {buf} local value(vim.bo[{buf}])*
{scope=nil, buf=buf}                      vim.bo[{buf}]                     :setlocal                                        *set {buf} local value(vim.bo[{buf}])*
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
local to window:
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
{scope=nil} = {scope=nil, win=0}            vim.o/vim.wo[0]                 :set           set {current win} global value    *set {current win → current buf} local value*
{scope=nil, win=win}                        vim.o/vim.wo[{win}]             :set           set {current win} global value    *set {current win → current buf} local value*

{scope="global"} = {scope="global", win=0}  vim.go                          :setglobal     *set {current win} global value*
{scope="global", win=win}                   vim.go                          :setglobal     *set {win} global value*

{scope="local"} = {scope="local", win=0}    vim.wo[0][0]                    :setlocal                                        *set {current win → current buf} local value*
{scope="local", win=win}                    vim.wo[{win}][0]                :setlocal                                        *set {win → current buf} local value(vim.bo[{buf}])*
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
global or local to window:
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
{scope=nil}                                 vim.o                           :set           set global value                  *remove {current win → current buf} local value*

{scope="global"}                            vim.go                          :setglobal     *set global value*
{scope="global", win=win}                   vim.go                          :setglobal     *set global value*

{scope=nil, win=win}                        vim.wo[{win}]=vim.wo[{win}][0]  :setlocal                                        *set {current win → current buf} local value*
{scope="local"} = {scope="local", win=0}    vim.wo[0]    =vim.wo[0][0]      :setlocal                                        *set {current win → current buf} local value*
{scope="local", win=win}                    vim.wo[{win}]=vim.wo[{win}][0]  :setlocal                                        *set {win → current buf} local value(vim.bo[{buf}])*
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--]]

--- @class (private) my.option
local M = vim._defer_require("my.option", {})

local GLOBAL = 1
local LOCAL_TO_BUFFER = 2
local GLOBAL_OR_LOCAL_TO_BUFFER = 3
local LOCAL_TO_WINDOW = 4
local GLOBAL_OR_LOCAL_TO_WINDOW = 5
local LOCAL_TO_TABPAGE = 6
local GLOBAL_OR_LOCAL_TO_TABPAGE = 7

--- @type table<string, my.option.Spec>
local options = {
  env = {
    type = "string",
    scope = { "global" },
    default = "pro",
    on_set = function(_, v)
      my.env.set(vim.api.nvim_create_namespace(v))
    end,
  },
  scroll_only = {
    type = "boolean",
    scope = { "win" },
    default = false,
  },
  cross_line = {
    type = "boolean",
    scope = { "global" },
    default = true,
  },
}

--- @param name string
local function validate_option_exist(name)
  assert(options[name], string.format('No such option "%s"', name))
end

local option_scopes = { ["global"] = true, ["local"] = true }

--- @param scope any
local function validate_option_scope(scope)
  assert(
    scope == nil or option_scopes[scope],
    string.format('my.option: invalid scope "%s" (expected nil, "global" or "local")', tostring(scope))
  )
end

--- @param target "buf"|"win"|"tab"|nil
--- @return integer|nil
local function resolve_option_handle(opts, target)
  local name
  for _, key in ipairs({ "buf", "win", "tab" }) do
    if opts[key] ~= nil then
      if name then
        error('my.option: "buf", "win", and "tab" are mutually exclusive', 2)
      end
      name = key
    end
  end
  if not target then
    return name and opts[name]
  end
  if target ~= name then
    return
  end
  return name and opts[name]
end

--- @param name string
--- @return integer
local function get_option_type(name)
  local spec = options[name]
  local c = 0
  for _, scope in ipairs(spec.scope) do
    if scope == "global" then
      c = c + GLOBAL
    elseif scope == "buf" then
      c = c + LOCAL_TO_BUFFER
    elseif scope == "win" then
      c = c + LOCAL_TO_WINDOW
    elseif scope == "tab" then
      c = c + LOCAL_TO_TABPAGE
    end
  end
  return c
end

--- @param name string
--- @return string
local function global_varname(name)
  return string.format("_opt_global_%s", name)
end

--- @param name string
--- @return string
local function local_varname(name)
  return string.format("_opt_local_%s", name)
end

--- @param key string
--- @return boolean
local function is_local_varname(key)
  return vim.startswith("_opt_local_", key)
end

--- @param name string
--- @param value any
local function set_global_value(name, value)
  my.g[global_varname(name)] = value
  my.util.try(options[name].on_set, name, value, { scope = "global" })
end

--- @param name string
--- @return any
local function get_global_value(name)
  local value = my.g[global_varname(name)]
  my.util.try(options[name].on_get, name, value, { scope = "global" })
  return value
end

--- @param buf integer
--- @param name string
--- @param value any
local function set_buf_local_value(buf, name, value)
  my.b[buf][local_varname(name)] = value
  my.util.try(options[name].on_set, name, value, { scope = "local", buf = buf })
end

--- @param buf integer
--- @param name string
--- @return any
local function get_buf_local_value(buf, name)
  local value = my.b[buf][local_varname(name)]
  my.util.try(options[name].on_get, name, value, { scope = "local", buf = buf })
  return value
end

--- @param buf integer
--- @param win integer
--- @param name string
--- @param value any
local function set_buf_win_local_value(buf, win, name, value)
  local str_win = tostring(win)
  local wininfos = my.b[buf]._wininfos or {}
  wininfos[str_win] = wininfos[str_win] or {}
  wininfos[str_win][local_varname(name)] = value
  my.b[buf]._wininfos = wininfos
  my.util.try(options[name].on_set, name, value, { scope = "local", win = win, buf = buf })
end

--- @param buf integer
--- @param win integer
--- @param name string
--- @return any
local function get_buf_win_local_value(buf, win, name)
  if not my.b[buf]._wininfos then
    return
  end
  local value = my.b[buf]._wininfos[tostring(win)][local_varname(name)]
  my.util.try(options[name].on_get, name, value, { scope = "local", win = win, buf = buf })
  return value
end

--- @param win integer
--- @param name string
--- @param value any
local function set_win_global_value(win, name, value)
  my.w[win][global_varname(name)] = value
  my.util.try(options[name].on_set, name, value, { scope = "global", win = win })
end

--- @param win integer
--- @param name string
--- @return any
local function get_win_global_value(win, name)
  local value = my.w[win][global_varname(name)]
  my.util.try(options[name].on_get, name, value, { scope = "global", win = win })
  return value
end

--- @type table<integer, {set: fun(name: string, value:any, opts: my.option.set.Opts), get: fun(name: string, opts: my.option.get.Opts): any}>
local handles = {
  [GLOBAL] = {
    set = function(name, value)
      set_global_value(name, value)
    end,
    get = function(name)
      return get_global_value(name)
    end,
  },
  [LOCAL_TO_BUFFER] = {
    set = function(name, value, opts)
      local buf = resolve_option_handle(opts, "buf")
      local scope = (opts.scope == nil and buf) and "local" or opts.scope
      if scope == nil or scope == "global" then
        assert(not buf, 'buf.option: "buf" not allowed with global scope')
        --- {scope=nil}
        --- {scope="global"}
        set_global_value(name, value)
      end

      if scope == nil or scope == "local" then
        --- {scope="local", buf=buf}
        --- {scope=nil, buf=buf}
        --- {scope="local"}
        set_buf_local_value(buf or vim.api.nvim_get_current_buf(), name, value)
      end
    end,
    get = function(name, opts)
      if opts.scope == "global" then
        --- {scope="global"}
        return get_global_value(name)
      end
      --- {scope="local", buf=buf}
      --- {scope=nil}
      --- {scope=nil, buf=buf}
      --- {scope="local"}
      return get_buf_local_value(resolve_option_handle(opts, "buf") or 0, name)
    end,
  },
  [GLOBAL_OR_LOCAL_TO_BUFFER] = {
    set = function(name, value, opts)
      local buf = resolve_option_handle(opts, "buf")
      local scope = (opts.scope == nil and buf) and "local" or opts.scope
      if scope == nil then
        --- {scope=nil}
        set_global_value(name, value)
        set_buf_local_value(0, name, nil)
      elseif scope == "global" then
        assert(not buf, 'my.option: "buf" not allowed with global scope')
        --- {scope="global"}
        set_global_value(name, value)
      elseif scope == "local" then
        --- {scope="local", buf=buf}
        --- {scope=nil, buf=buf}
        --- {scope="local"}
        set_buf_local_value(buf or vim.api.nvim_get_current_buf(), name, value)
      end
    end,
    get = function(name, opts)
      local scope = opts.scope
      local global_value = get_global_value(name)
      if scope == "global" then
        --- {scope="global"}
        return global_value
      end
      local buf = resolve_option_handle(opts, "buf")
      scope = (scope == nil and buf) and "local" or scope
      local local_value = get_buf_local_value(buf or vim.api.nvim_get_current_buf(), name)
      if scope == "local" then
        --- {scope="local", buf=buf}
        --- {scope="local"}
        --- {scope=nil, buf=buf}
        return local_value
      elseif scope == nil then
        --- {scope=nil}
        return local_value == nil and global_value or local_value
      end
    end,
  },
  [LOCAL_TO_WINDOW] = {
    set = function(name, value, opts)
      local scope = opts.scope
      local win = resolve_option_handle(opts, "win") or 0
      win = win == 0 and vim.api.nvim_get_current_win() or win
      if scope == nil or scope == "global" then
        --- {scope="global", win=win}
        --- {scope=nil}
        --- {scope=nil, win=win}
        --- {scope="global"}
        set_win_global_value(win, name, value)
      end
      if scope == nil or scope == "local" then
        --- {scope="local", win=win}
        --- {scope=nil}
        --- {scope=nil, win=win}
        --- {scope="local"}
        set_buf_win_local_value(vim.api.nvim_win_get_buf(win), win, name, value)
      end
    end,
    get = function(name, opts)
      local scope = opts.scope
      local win = resolve_option_handle(opts, "win") or 0
      win = win == 0 and vim.api.nvim_get_current_win() or win
      if scope == "global" then
        --- {scope="global"}
        --- {scope="global", win=win}
        return get_win_global_value(win, name)
      end
      --- {scope="local", win=win}
      --- {scope=nil}
      --- {scope=nil, win=win}
      --- {scope="local"}
      return get_buf_win_local_value(vim.api.nvim_win_get_buf(win), win, name)
    end,
  },
  [GLOBAL_OR_LOCAL_TO_WINDOW] = {
    set = function(name, value, opts)
      local scope = opts.scope
      if scope == "global" then
        --- {scope="global"}
        --- {scope="global", win=win}
        set_global_value(name, value)
        return
      end
      local win = resolve_option_handle(opts, "win")
      scope = (scope == nil and win) and "local" or scope
      win = win or 0
      win = win == 0 and vim.api.nvim_get_current_win() or win
      if scope == nil then
        --- {scope=nil}
        set_global_value(name, value)
        set_buf_win_local_value(vim.api.nvim_win_get_buf(win), win, name, nil)
      elseif scope == "local" then
        --- {scope="local", win=win}
        --- {scope="local"} = {scope="local", win=0}
        --- {scope=nil, win=win} = {scope="local", win=win}
        set_buf_win_local_value(vim.api.nvim_win_get_buf(win), win, name, value)
      end
    end,
    get = function(name, opts)
      local scope = opts.scope
      local global_value = get_global_value(name)
      if scope == "global" then
        --- {scope="global"}
        --- {scope="global", win=win}
        return global_value
      end
      local win = resolve_option_handle(opts, "win")
      scope = (scope == nil and win) and "local" or scope
      win = win or 0
      win = win == 0 and vim.api.nvim_get_current_win() or win
      local local_value = get_buf_win_local_value(vim.api.nvim_win_get_buf(win), win, name)
      if scope == "local" then
        --- {scope="local", win=win}
        --- {scope="local"}
        --- {scope=nil, win=win}
        return local_value
      end
      --- {scope=nil}
      return local_value == nil and global_value or local_value
    end,
  },
  [LOCAL_TO_TABPAGE] = {
    set = function(name, value, opts) end,
    get = function(name, opts) end,
  },
  [GLOBAL_OR_LOCAL_TO_TABPAGE] = {
    set = function(name, value, opts) end,
    get = function(name, opts) end,
  },
}

--- @param name string
--- @param value any
--- @param opts? my.option.set.Opts
function M.set(name, value, opts)
  vim.validate("name", name, "string")
  vim.validate("opts", opts, "table", true)
  opts = opts or {}
  validate_option_exist(name)
  validate_option_scope(opts.scope)
  local handle = handles[get_option_type(name)]
  assert(handle, "my.option: No such option type")
  handle.set(name, value, opts)
end

--- @param name string
--- @param opts? my.option.get.Opts
function M.get(name, opts)
  vim.validate("name", name, "string")
  vim.validate("opts", opts, "table", true)
  opts = opts or {}
  validate_option_exist(name)
  validate_option_scope(opts.scope)
  local handle = handles[get_option_type(name)]
  assert(handle, "my.option: No such option type")
  return handle.get(name, opts)
end

function M._init_()
  local function copy_last_win_buf_local_value(win, buf, wininfos)
    local wininfo = {}
    local last_win = my.b[buf].last_win
    for key, value in pairs(wininfos[tostring(last_win)]) do
      if is_local_varname(key) then
        wininfo[key] = value
      end
    end
    wininfos[tostring(win)] = wininfo
    my.b[buf]._wininfos = wininfos
  end

  --- @param win integer
  --- @param buf integer
  local function init_local_to_window_options(win, buf)
    for name, _ in pairs(options) do
      local option_type = get_option_type(name)
      if option_type == LOCAL_TO_WINDOW then
        local wininfos = my.b[buf]._wininfos

        -- exist buf not first enter this window
        if wininfos and wininfos[tostring(win)] then
          return
        end

        if not wininfos then
          -- new buf first enter window
          local win_global_value = M.get(name, { scope = "global", win = win })
          M.set(name, win_global_value, { scope = "local", win = win })
        else
          -- exist buf first enter window
          copy_last_win_buf_local_value(win, buf, wininfos)
        end
        -- update last window
        my.b[buf].last_win = win
      elseif option_type == GLOBAL_OR_LOCAL_TO_WINDOW then
        local wininfos = my.b[buf]._wininfos
        -- exist buf first enter win
        if wininfos and not wininfos[tostring(win)] then
          copy_last_win_buf_local_value(win, buf, wininfos)
          my.b[buf].last_win = win
        end
      end
    end
  end
  vim.api.nvim_create_autocmd("VimEnter", {
    once = true,
    callback = function()
      for name, spec in pairs(options) do
        if name ~= "env" then
          local option_type = get_option_type(name)
          if option_type == GLOBAL then
            M.set(name, spec.default)
          elseif option_type == LOCAL_TO_BUFFER then
            M.set(name, spec.default, { scope = "global" })
            M.set(name, spec.default, { scope = "local", buf = 0 })
          elseif option_type == GLOBAL_OR_LOCAL_TO_BUFFER then
            M.set(name, spec.default, { scope = "global" })
          elseif option_type == LOCAL_TO_WINDOW then
            M.set(name, spec.default, { scope = "global", win = 0 })
            M.set(name, spec.default, { scope = "local", win = 0 })
            --- first buffer enter first window
            my.b[0].last_win = vim.api.nvim_get_current_win()
          elseif option_type == GLOBAL_OR_LOCAL_TO_WINDOW then
            M.set(name, spec.default, { scope = "global" })
          end
        end
      end
    end,
  })
  vim.api.nvim_create_autocmd("BufNew", {
    callback = function(ev)
      for name, _ in pairs(options) do
        local option_type = get_option_type(name)
        if option_type == LOCAL_TO_BUFFER then
          local global_value = M.get(name, { scope = "global" })
          M.set(name, global_value, { buf = ev.buf })
        end
      end
    end,
  })
  -- new window global value = copy(last window global value)
  vim.api.nvim_create_autocmd("WinNewPre", {
    callback = function(ev)
      --- source win
      local source_win = ev.win
      vim.api.nvim_create_autocmd("WinNew", {
        once = true,
        callback = function(_ev)
          -- target win
          local new_win = _ev.win
          for name, _ in pairs(options) do
            local option_type = get_option_type(name)
            if option_type == LOCAL_TO_WINDOW then
              local old_win_global_value = M.get(name, { scope = "global", win = source_win })
              M.set(name, old_win_global_value, { scope = "global", win = new_win })
            end
          end
          --- WinNew.ev.buf: old win buf
          local old_win_buf = _ev.buf
          --- :h BufWinEnter
          --- :vsp :sp without params
          vim.schedule(function()
            local new_win_buf = vim.api.nvim_win_get_buf(new_win)
            if new_win_buf == old_win_buf then
              init_local_to_window_options(new_win, new_win_buf)
            end
          end)
        end,
      })
    end,
  })
  vim.api.nvim_create_autocmd("BufWinEnter", {
    callback = function(ev)
      init_local_to_window_options(ev.win, ev.buf)
    end,
  })
end

return M
