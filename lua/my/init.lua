--- @class my.g: { [string]: any }
--- @class my.b: vim.var_accessor
--- @class my.w: vim.var_accessor
--- @class my.t: vim.var_accessor
--- @class my.v
--- @field in_global_cmd true|nil
--- @field mode "io"|nil
--- @field ioperator "y"|"d"

--- @class my
--- @field [-1] my
--- @field env my.env
--- @field command my.command
--- @field keymap my.keymap
--- @field keymaps my.keymaps
--- @field window my.window
--- @field multicursor my.multicursor
--- @field insert my.insert
--- @field operator my.operator
--- @field motion my.motion
--- @field edit my.edit
--- @field util my.util
--- @field private option my.option
--- @field private var my.var
--- @field atom my.atom
--- @field lsp my.lsp
--- @field g my.g
--- @field v my.v
--- @field b my.b
--- @field w my.w
--- @field t my.t
--- @field go my.g
--- @field bo my.b
--- @field wo my.w
--- @field to my.t
--- @field buf my.buf
--- @field win my.win
--- @field ui my.ui
--- @field treesitter my.treesitter
--- @field module my.module
--- @field key my.key
--- @field autocmd my.autocmd
--- @field mode my.mode
--- @field cmdwin my.cmdwin
_G.my = _G.my
  or {
    [-1] = setmetatable({}, {
      __index = function(t, k)
        if my._submodules[k] then
          t[k] = require("my." .. k)
          return t[k]
        end
      end,
    }),
  }

my._submodules = {
  command = true,
  keymap = true,
  keymaps = true,
  window = true,
  multicursor = true,
  operator = true,
  option = true,
  var = true,
  util = true,
  env = true,
  lsp = true,
  atom = true,
  motion = true,
  insert = true,
  edit = true,
  buf = true,
  win = true,
  ui = true,
  treesitter = true,
  module = true,
  key = true,
  autocmd = true,
  mode = true,
  cmdwin = true,
}

local function accesss_my(paths)
  local t = my[-1]
  for _, path in ipairs(paths) do
    local value = t[path]
    if value == nil then
      break
    end
    t = value
  end
  return t
end

--- @param t table
--- @return boolean
local function is_only_index_metatable(t)
  local metatable = getmetatable(t)
  if not metatable then
    return false
  end
  local keys = vim.tbl_keys(metatable)
  if #keys == 1 and keys[1] == "__index" then
    return true
  end
  return false
end

local function create_root(parent_root, path)
  local root = vim.tbl_extend("force", {}, parent_root or {})
  root[#root + 1] = path
  return root
end

local function get_proxy_module(root, mod)
  return setmetatable({ ["[[__root__]]"] = root }, {
    __index = function(t, k)
      if type(mod) == "function" then
        mod = mod()
      end
      local value = mod and mod[k]
      if value then
        if type(value) == "table" and is_only_index_metatable(value) then
          t[k] = get_proxy_module(create_root(root, k), value)
          return t[k]
        end
        return value
      else
        local _mod = accesss_my(root)
        local _value = _mod and _mod[k]
        if type(_value) == "table" and is_only_index_metatable(_value) then
          t[k] = get_proxy_module(create_root(root, k), value)
          return t[k]
        end
        return _value
      end
    end,
  })
end

setmetatable(my, {
  __index = function(t, key)
    if key == "env" then
      t[key] = require("my." .. key)
      return t[key]
    end
    if type(key) == "number" then
      return my.env.get(key)
    end
    t[key] = get_proxy_module({ key }, function()
      return (my.env.get(0) or {})[key]
    end)
    return t[key]
  end,
})

do
  local var_accessor = {
    setvar = function(scope, handle, k, v)
      if handle then
        local vars = vim[scope][handle].my or {}
        vars[k] = v
        vim[scope][handle].my = vars
      else
        local vars = vim[scope].my or {}
        vars[k] = v
        vim[scope].my = vars
      end
      return true
    end,
    getvar = function(scope, handle, k)
      if handle then
        if vim[scope][handle].my == nil then
          return nil
        end
        return vim[scope][handle].my[k]
      else
        if vim[scope].my == nil then
          return nil
        end
        return vim[scope].my[k]
      end
    end,
  }

  local predefined_var_accessor = {
    setvar = function(_, _, k, v)
      return my.var.set(k, v, true)
    end,
    getvar = function(_, _, k)
      return my.var.get(k)
    end,
  }
  local option_accessor = {
    setvar = function(scope, handle, k, v)
      return my.option.set(scope, handle, k, v)
    end,
    getvar = function(scope, handle, k)
      return my.option.get(scope, handle, k)
    end,
  }

  local scopes = {
    ["O"] = {
      setvar = function(_, _, k, v)
        return my.option._set(k, v)
      end,
      getvar = function(_, _, k)
        return my.option._get(k)
      end,
    },
    ["Go"] = {
      setvar = function(_, _, k, v)
        return my.option._set(k, v, { scope = "global" })
      end,
      getvar = function(_, _, k)
        return my.option._get(k, { scope = "global" })
      end,
    },
    ["Bo"] = {
      setvar = function(_, buf, k, v)
        return my.option._set(k, v, { buf = buf or 0 })
      end,
      getvar = function(_, buf, k)
        return my.option._get(k, { buf = buf or 0 })
      end,
    },
    ["Wo"] = {
      setvar = function(_, win, k, v)
        return my.option._set(k, v, { win = win or 0 })
      end,
      getvar = function(_, win, k)
        return my.option._get(k, { win = win or 0 })
      end,
    },
    ["go"] = option_accessor,
    ["bo"] = option_accessor,
    ["wo"] = option_accessor,
    ["to"] = option_accessor,
    ["g"] = var_accessor,
    ["b"] = var_accessor,
    ["w"] = var_accessor,
    ["t"] = var_accessor,
    ["v"] = predefined_var_accessor,
  }

  --- @param scope string
  --- @param handle any
  --- @param k any
  --- @param v any
  --- @return boolean|nil
  function my._setvar(scope, handle, k, v)
    if not scopes[scope] then
      return false
    end
    return scopes[scope].setvar(scope, handle, k, v)
  end

  --- @param scope string
  --- @param handle? false|integer
  --- @param k any
  --- @return any
  function my._getvar(scope, handle, k)
    if not scopes[scope] then
      return
    end
    return scopes[scope].getvar(scope, handle, k)
  end

  --- @param winid? integer
  --- @param bufnr? integer
  --- @return vim.wo
  local function new_win_opt_accessor(winid, bufnr)
    if bufnr ~= nil and bufnr ~= 0 then
      error("only bufnr=0 is supported")
    end

    return setmetatable({}, {
      __index = function(_, k)
        if bufnr == nil and type(k) == "number" then
          --- @cast k integer
          if winid == nil then
            return new_win_opt_accessor(k)
          else
            return new_win_opt_accessor(winid, k)
          end
        end

        return my.option._get(k, {
          scope = bufnr and "local" or nil,
          win = winid or 0,
        })
      end,

      __newindex = function(_, k, v)
        my.option._set(k, v, {
          scope = bufnr and "local" or nil,
          win = winid or 0,
        })
      end,
    })
  end

  --- @param scope string
  --- @param handle? false|integer
  --- @return vim.var_accessor
  local function make_dict_accessor(scope, handle)
    vim.validate("scope", scope, "string")
    local mt = {}
    --- @param k string
    --- @param v any
    function mt.__newindex(_, k, v)
      return my._setvar(scope, handle, k, v)
    end

    --- @param k string|integer
    function mt.__index(_, k)
      if handle == nil and type(k) == "number" then
        return make_dict_accessor(scope, k)
      end
      return my._getvar(scope, handle, k)
    end
    return setmetatable({}, mt)
  end

  my.g = make_dict_accessor("g", false)
  my.b = make_dict_accessor("b", nil)
  my.w = make_dict_accessor("w", nil)
  my.t = make_dict_accessor("t", nil)

  my.go = make_dict_accessor("go", false)
  my.bo = make_dict_accessor("bo", nil)
  my.wo = make_dict_accessor("wo", nil)
  my.to = make_dict_accessor("to", nil)
  my.v = make_dict_accessor("v", false)

  my.O = make_dict_accessor("O", false)
  my.Go = make_dict_accessor("Go", false)
  my.Bo = make_dict_accessor("Bo", nil)
  my.Wo = new_win_opt_accessor()
end

do
  function my.trim_current_line()
    local lnum = vim.fn.line(".")
    my.buf.trim_lines(0, lnum - 1, lnum)
  end

  function my.trim_current_line_trail()
    local lnum = vim.fn.line(".")
    my.buf.trim_lines(0, lnum - 1, lnum, { mode = "trail" })
  end

  function my.trim_current_line_lead()
    local lnum = vim.fn.line(".")
    my.buf.trim_lines(0, lnum - 1, lnum, { mode = "lead" })
  end

  vim.keymap.set("n", "<Plug>(my.trim_current_line)", "<Cmd>lua my.trim_current_line()<Cr>")
  vim.keymap.set("n", "<Plug>(my.trim_current_line_lead)", "<Cmd>lua my.trim_current_line_lead()<Cr>")
  vim.keymap.set("n", "<Plug>(my.trim_current_line_trail)", "<Cmd>lua my.trim_current_line_trail()<Cr>")

  vim.api.nvim_create_user_command("TrimLine", function(args)
    if args.range == 0 then
      vim.api.nvim_feedkeys(vim.keycode("<Plug>(my.trim_current_line)"), "nt", false)
      return
    end
    my.buf.trim_lines(0, args.line1 - 1, args.line2)
  end, { range = true })

  vim.api.nvim_create_user_command("TrimLineTrail", function(args)
    if args.range == 0 then
      vim.api.nvim_feedkeys(vim.keycode("<Plug>(my.trim_current_line_trail)"), "nt", false)
      return
    end
    my.buf.trim_lines(0, args.line1 - 1, args.line2, { mode = "trail" })
  end, { range = true })

  vim.api.nvim_create_user_command("TrimLineLead", function(args)
    if args.range == 0 then
      vim.api.nvim_feedkeys(vim.keycode("<Plug>(my.trim_current_line_lead)"), "nt", false)
      return
    end
    my.buf.trim_lines(0, args.line1 - 1, args.line2, { mode = "lead" })
  end, { range = true })
end

do
  --- @param WORD boolean|nil
  local function trim_cword_trail(WORD)
    if (WORD and not my.win.cursor.at_WORD(0)) or (not WORD and not my.win.cursor.at_word(0)) then
      return
    end
    local pattern = WORD and [[\S\+]] or [[\(\%(\%(\k\)\@!\S\)\+\)\|\(\k\+\)]]
    local cursor = vim.api.nvim_win_get_cursor(0)
    local matches = my.buf.search(0, pattern, cursor, {
      limit = 2,
      strict = false,
      kind = "char",
    })
    local cword_match = matches[1]
    local nword_match = matches[2]
    if not nword_match then
      local line = vim.api.nvim_buf_get_lines(0, cword_match.start_row - 1, cword_match.start_row, true)[1]
      vim.api.nvim_buf_set_lines(
        0,
        cword_match.start_row - 1,
        cword_match.start_row,
        true,
        { line:sub(1, cword_match.end_col) }
      )
      return
    end
    if cword_match.end_col == nword_match.start_col then
      return
    end
    if cword_match.start_row == nword_match.start_row then
      local line = vim.api.nvim_buf_get_lines(0, cword_match.start_row - 1, cword_match.start_row, true)[1]
      local left_part = line:sub(1, cword_match.end_col)
      local right_part = line:sub(nword_match.start_col + 1)
      vim.api.nvim_buf_set_lines(0, cword_match.start_row - 1, cword_match.start_row, true, { left_part .. right_part })
    else
      local line = vim.api.nvim_buf_get_lines(0, cword_match.start_row - 1, cword_match.start_row, true)[1]
      local new_line = line:sub(1, cword_match.end_col)
      vim.api.nvim_buf_set_lines(0, cword_match.start_row - 1, cword_match.start_row, true, { new_line })
    end
  end

  --- @param WORD boolean|nil
  local function trim_cword_lead(WORD)
    if (WORD and not my.win.cursor.at_WORD(0)) or (not WORD and not my.win.cursor.at_word(0)) then
      return
    end
    local pattern = WORD and [[\S\+]] or [[\(\%(\%(\k\)\@!\S\)\+\)\|\(\k\+\)]]
    local cursor = vim.api.nvim_win_get_cursor(0)
    local matches = my.buf.search(0, pattern, cursor, {
      strict = false,
      kind = "char",
      limit = 2,
      backward = true,
    })
    local cword_match = matches[1]
    local nword_match = matches[2]
    if not nword_match then
      local line = vim.api.nvim_buf_get_lines(0, cword_match.start_row - 1, cword_match.start_row, true)[1]
      local new_line = line:sub(cword_match.start_col + 1)
      vim.api.nvim_buf_set_lines(0, cword_match.start_row - 1, cword_match.start_row, true, { new_line })
      cursor[2] = cursor[2] + #new_line - #line
      vim.api.nvim_win_set_cursor(0, cursor)
      return
    end
    if cword_match.start_col == nword_match.end_col then
      return
    end
    if cword_match.start_row == nword_match.start_row then
      local line = vim.api.nvim_buf_get_lines(0, cword_match.start_row - 1, cword_match.start_row, true)[1]
      local new_line = line:sub(1, nword_match.end_col) .. line:sub(cword_match.start_col + 1)
      vim.api.nvim_buf_set_lines(0, cword_match.start_row - 1, cword_match.start_row, true, { new_line })
      cursor[2] = cursor[2] + #new_line - #line
    else
      local line = vim.api.nvim_buf_get_lines(0, cword_match.start_row - 1, cword_match.start_row, true)[1]
      local new_line = line:sub(cword_match.start_col + 1)
      cursor[2] = cursor[2] + #new_line - #line
      vim.api.nvim_buf_set_lines(0, cword_match.start_row - 1, cword_match.start_row, true, { new_line })
    end
    vim.api.nvim_win_set_cursor(0, cursor)
  end

  function my.trim_cword_trail()
    trim_cword_trail()
  end

  function my.trim_cWORD_trail()
    trim_cword_trail(true)
  end

  function my.trim_cword_lead()
    trim_cword_lead()
  end

  function my.trim_cWORD_lead()
    trim_cword_lead(true)
  end

  function my.trim_cword()
    trim_cword_trail()
    trim_cword_lead()
  end
end

do
  function my.delete_surround() end
end

do
  --- @return boolean
  local function is_subclass(class1, class2)
    local static = getmetatable(class1.static).__index

    while static do
      if static == class2.static then
        return true
      end
      local mt = getmetatable(static)
      static = mt and mt.__index
    end

    return false
  end

  --- @return boolean
  local function is_instance(instance, class)
    local prototype = getmetatable(instance).__index

    while prototype do
      if prototype == class.__prototype__ then
        return true
      end
      local mt = getmetatable(prototype)
      prototype = mt and mt.__index
    end

    return false
  end

  local create_class

  --- @param name string
  local function extend(base, name)
    return create_class(name, base)
  end

  --- @param name string
  function create_class(name, base)
    local class = {
      name = name,
      __prototype__ = setmetatable({ is_instance_of = is_instance }, { __index = base and base.__prototype__ or {} }),
      static = setmetatable({
        is_subclass_of = is_subclass,
        extend = extend,
      }, { __index = base and base.static or {} }),
    }

    local super_mt = base
        and {
          __index = function(self, _k)
            local value = base.__prototype__[_k]
            if type(value) == "function" then
              return function(_, ...)
                return value(self.__instance__, ...)
              end
            end
            return value
          end,
          __call = function(self, ...)
            local init = rawget(base.__prototype__, "init")
            if type(init) == "function" then
              init(self.__instance__, ...)
            end
          end,
        }
      or nil

    setmetatable(class, {
      __index = class.static,
      __newindex = function(_, k, v)
        class.__prototype__[k] = v
      end,
      __call = function(_, ...)
        local instance = {}
        setmetatable(instance, { __index = class.__prototype__ })
        if super_mt then
          instance.super = setmetatable({ __instance__ = instance }, super_mt)
        end
        local init = rawget(class.__prototype__, "init")
        if type(init) == "function" then
          init(instance, ...)
        end
        return instance
      end,
    })
    return class
  end
  --- @class my.Class<T>
  --- @field name string
  --- @field is_subclass_of fun(self: T, class2): boolean
  --- @field extend fun(self: T, name: string): T
  --- @overload fun(...): my.Instance|T

  --- @class my.Instance<T>
  --- @field super T
  --- @field is_instance_of fun(self: my.Instance<T>, class): boolean

  ---@generic T
  ---@param name T
  ---@return my.Class<T>
  function my.class(name)
    return create_class(name)
  end
end

do
  --- @param hooks {leave_pre?: fun(ev: vim.api.keyset.create_autocmd.callback_args), leave?: fun(ev: vim.api.keyset.create_autocmd.callback_args), enter?: fun(ev: vim.api.keyset.create_autocmd.callback_args), changed?: fun(ev: vim.api.keyset.create_autocmd.callback_args)}
  local function on_cmdline_once(hooks)
    vim.api.nvim_create_autocmd("CmdlineEnter", {
      callback = function(ev)
        if type(hooks.enter) == "function" then
          hooks.enter(ev)
        end
        local leaves = {}
        if type(hooks.leave) == "function" then
          table.insert(leaves, hooks.leave)
        end
        if type(hooks.leave_pre) == "function" then
          vim.api.nvim_create_autocmd("CmdlineLeavePre", {
            callback = function(ev)
              hooks.leave_pre(ev)
              return true
            end,
          })
        end
        if type(hooks.changed) == "function" then
          local id = vim.api.nvim_create_autocmd("CmdlineChanged", {
            callback = function(ev)
              hooks.changed(ev)
            end,
          })
          table.insert(leaves, function()
            vim.api.nvim_del_autocmd(id)
          end)
        end
        if #leaves ~= 0 then
          vim.api.nvim_create_autocmd("CmdlineLeave", {
            callback = function(ev)
              for _, leave in ipairs(leaves) do
                leave(ev)
              end
              return true
            end,
          })
        end
        return true
      end,
    })
  end

  local function re_visual()
    vim.cmd("normal! gv")
  end

  local need_re_visual_cmds = { "ls", "buffers" }

  local function x_input_command()
    local cmdline
    local leave_pre = function()
      cmdline = vim.fn.getcmdline()
      vim.v.errmsg = ""
    end

    local leave = function()
      local had_exec = not vim.v.event.abort
      vim.schedule(function()
        if vim.v.errmsg ~= "" then
          re_visual()
          return
        end
        if had_exec then
          local cmd_info = vim.api.nvim_parse_cmd(cmdline)
          if vim.list_contains(need_re_visual_cmds, cmd_info.cmd) then
            re_visual()
            return
          end
        end
      end)
    end

    on_cmdline_once({
      leave_pre = leave_pre,
      leave = leave,
    })
    vim.api.nvim_feedkeys(":", "n", false)
  end

  function my.input_command()
    local mode = vim.api.nvim_get_mode().mode
    if mode == "i" then
      vim.api.nvim_feedkeys(vim.keycode("<C-o>:"), "n", false)
    elseif mode == "s" then
      on_cmdline_once({
        leave = function()
          vim.cmd("normal! gv")
        end,
      })
      vim.api.nvim_feedkeys(vim.keycode("<C-o>:"), "n", false)
    elseif vim.list_contains({ "v", "V", "" }, mode) then
      x_input_command()
    end
  end
end

do
  local function validate_count_type(count)
    if type(count) == "number" then
      return
    end
    vim.notify(string.format("my.search_str_from: count expected number, but got %s", type(count)))
  end

  --- @class my.search_str.Result
  --- @field start integer
  --- @field end_ integer
  --- @field text? string

  --- @class my.search_str.Opts
  --- @field count? integer default 1
  --- @field strict? boolean default true

  --- @param str string
  --- @param pattern string
  --- @param pos integer
  --- @param opts? my.search_str.Opts
  --- @return my.search_str.Result[]
  function my.search_str(str, pattern, pos, opts)
    vim.validate("str", str, "string")
    vim.validate("pattern", pattern, "string")
    vim.validate("pos", pos, "number")
    vim.validate("opts", opts, "table", true)
    opts = opts or {}
    local count = opts.count or 1
    validate_count_type(count)
    count = math.floor(count)
    local strict = opts.strict ~= false
    local backward = count < 0
    count = math.abs(count)

    if count == 0 then
      return {}
    end

    local regex = vim.regex(pattern)
    local results = {}

    local insert
    if backward then
      insert = function(start, end_)
        table.insert(results, {
          start = #str - end_,
          end_ = #str - start,
        })
      end
      pos = #str - pos
      str = str:reverse()
    else
      insert = function(start, end_)
        table.insert(results, {
          start = start,
          end_ = end_,
        })
      end
    end

    --- @param s string
    --- @param base integer
    local function search(s, base)
      local start, end_ = regex:match_str(s:sub(base + 1))
      if start == nil then
        return
      end
      start = start + base
      end_ = end_ + base

      if start < pos then
        if not strict and end_ > pos then
          goto found
        else
          goto next
        end
      else
        goto found
      end

      ::found::
      insert(start, end_)
      if #results == count then
        return
      end
      ::next::
      search(s, end_)
    end

    search(str, 0)
    return results
  end
end

do
  my.mode.create({
    mode = "io",
    pmode = "i",
    key = "<C-M-F13>",
    enter = function(ctx)
      my.var.set("ioperator", ctx.operator)
      vim.api.nvim_exec_autocmds("User", {
        pattern = "MyModeEnter",
        data = { mode = "io" },
      })
      vim.api.nvim_exec_autocmds("User", {
        pattern = "MyModeEnter:io",
        data = { mode = "io" },
      })
    end,
  })

  --- @param operator "y"|"d"
  function my.start_insert_operator(operator)
    my.mode.enter("io", {
      operator = operator,
    })
  end
end

do
  if vim.env.TERM == "xterm-ghostty" or vim.env.TERM == "tmux-256color" then
    my.key.set("<c-9>", "<F19>")
    my.key.set("<c-0>", "<F18>")
    my.key.set("<c-bs>", "<F17>")
    my.key.set("<m-space>", "<C-esc>")
    my.key.set("<c-space>", "<S-esc>")
  end
end

do
  my.wo.cross_line = true
  my.option._init_()
  -- vim.api.nvim_create_autocmd("BufNew", {
  --   callback = function()
  --     my.option.init
  --   end,
  -- })
end
