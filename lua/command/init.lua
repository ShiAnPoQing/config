local function has_local_dir(name)
  if name == "b" then
    local output = vim.api.nvim_exec2("verb pwd", { output = true }).output
    return output:find("^%[buffer%]") and true
  end
  if name == "l" then
    return vim.fn.haslocaldir(0) == 1
  end
  if name == "t" then
    return vim.fn.haslocaldir(-1, 0) == 1
  end
end

local function echo_cwd(register)
  local current
  local messages = {}

  local function format_title(name, hl)
    return { string.format("[%s]", name), hl }
  end

  local function format_path(path, hl)
    return { string.format("%s\n", path), hl }
  end

  local function append_message(name, hl1, path, hl2)
    local t, g, p = format_title(name, hl1), { " " }, format_path(path, hl2)
    table.insert(messages, t)
    table.insert(messages, g)
    table.insert(messages, p)
  end

  if has_local_dir("b") then
    local b = vim.fn.getcwd()
    append_message("buffer", "Title", b)
    current = b
  end

  if has_local_dir("l") then
    local l = vim.fn.getcwd(0)
    append_message("window", "Title", l)
    current = current or l
  end

  if has_local_dir("t") then
    local t = vim.fn.getcwd(-1, 0)
    append_message("tabpage", "Title", t)
    current = current or t
  end

  local g = vim.fn.getcwd(-1, -1)
  if not current or current ~= g then
    append_message("global", "Title", g)
  end

  local last_message = messages[#messages]
  last_message[1] = last_message[1]:gsub("\n", "")
  vim.api.nvim_echo(messages, false)
  if register then
    local text = ""
    for _, message in ipairs(messages) do
      text = text .. message[1]
    end
    vim.fn.setreg(register, text)
  end
end

my.command.create("Pwd", echo_cwd, { bar = true })

my.command.create("Gedit", function(args)
  if args.args == "" then
    vim.cmd("e")
    return
  end
  local cd_path = vim.fn.getcwd(-1, -1)
  vim.cmd("e " .. cd_path .. "/" .. args.args)
end, {
  nargs = "?",
  bar = true,
  complete = function(arg_lead)
    local cd_path = vim.fn.getcwd(-1, -1)
    local full_lead = cd_path .. "/" .. arg_lead
    local candidates = vim.fn.getcompletion(full_lead, "file")
    local relative_candidates = {}
    for _, cand in ipairs(candidates) do
      local rel = cand:sub(#cd_path + 2)
      table.insert(relative_candidates, rel)
    end
    return relative_candidates
  end,
})

my.command.create("Ledit", function(args)
  if args.args == "" then
    vim.cmd("e")
    return
  end
  local cd_path = vim.fn.getcwd(0)
  vim.cmd("e " .. cd_path .. "/" .. args.args)
end, {
  nargs = "?",
  bar = true,
  complete = function(arg_lead)
    local cd_path = vim.fn.getcwd(0)
    local full_lead = cd_path .. "/" .. arg_lead
    local candidates = vim.fn.getcompletion(full_lead, "file")
    local relative_candidates = {}
    for _, cand in ipairs(candidates) do
      local rel = cand:sub(#cd_path + 2)
      table.insert(relative_candidates, rel)
    end
    return relative_candidates
  end,
})

my.command.create("Tedit", function(args)
  if args.args == "" then
    vim.cmd("e")
    return
  end
  local cd_path = vim.fn.getcwd(-1, 0)
  vim.cmd("e " .. cd_path .. "/" .. args.args)
end, {
  nargs = "?",
  bar = true,
  complete = function(arg_lead)
    local cd_path = vim.fn.getcwd(-1, 0)
    local full_lead = cd_path .. "/" .. arg_lead
    local candidates = vim.fn.getcompletion(full_lead, "file")
    local relative_candidates = {}
    for _, cand in ipairs(candidates) do
      if cand ~= cd_path .. "/" then
        local rel = cand:sub(#cd_path + 2)
        table.insert(relative_candidates, rel)
      end
    end
    return relative_candidates
  end,
})

my.command.create("Put", function(args)
  local result = vim.api.nvim_exec2(args.args, { output = true })
  vim.api.nvim_put(vim.split(result.output, "\n", { plain = true }), "l", args.bang and true or false, false)
end, {
  nargs = "*",
  bang = true,
  complete = "command",
})

my.command.create("Bcd", function()
  local path = vim.fn.expand("%:p:h")
  if path ~= nil and vim.uv.fs_stat(path) then
    vim.cmd.bcd(path)
    vim.api.nvim_echo({ { "cwd: " .. vim.fn.getcwd(), "Normal" } }, true, {})
  end
end)

my.command.create("Cd", function()
  local path = vim.fn.expand("%:p:h")
  if path ~= nil and vim.uv.fs_stat(path) then
    vim.cmd.cd(path)
    vim.api.nvim_echo({ { "cwd: " .. vim.fn.getcwd(), "Normal" } }, true, {})
  end
end)

my.command.create("Tcd", function()
  local path = vim.fn.expand("%:p:h")
  if path ~= nil and vim.uv.fs_stat(path) then
    vim.cmd.tcd(path)
    vim.api.nvim_echo({ { "cwd: " .. vim.fn.getcwd(), "Normal" } }, true, {})
  end
end)

my.command.create("Lcd", function()
  local path = vim.fn.expand("%:p:h")
  if path ~= nil and vim.uv.fs_stat(path) then
    vim.cmd.lcd(path)
    vim.api.nvim_echo({ { "cwd: " .. vim.fn.getcwd(), "Normal" } }, true, {})
  end
end)

require("command.commands.buffer")
require("command.commands.help")
require("command.commands.tabpage")

vim.keymap.set("n", "<Plug>(InsertCascading)", "<Cmd>lua _insert_cmd_cascading()<CR>")

local insert_text
local cascade_count = 0

_G._insert_cmd_cascading = function()
  cascade_count = cascade_count + 1
  local current_cascade_count = cascade_count
  local cursor = vim.api.nvim_win_get_cursor(0)
  vim.api.nvim_buf_set_lines(0, cursor[1], cursor[1], false, { insert_text })
  vim.schedule(function()
    if cascade_count ~= current_cascade_count then
      return
    end
    insert_text = nil
    my.multicursor.clear(0, 0, -1)
  end)
end

vim.api.nvim_create_user_command("Insert", function()
  if my.v.in_global_cmd then
    vim.cmd("normal! Q")
    local group = vim.api.nvim_create_augroup("my.insert_cmd", { clear = true })
    vim.api.nvim_create_autocmd("CmdAtom", {
      group = group,
      callback = function()
        vim.ui.input({ prompt = ">" }, function(input)
          if not input or input == "" then
            my.multicursor.clear(0, 0, -1)
            return
          end
          insert_text = input
          vim.api.nvim_feedkeys(vim.keycode("<Plug>(InsertCascading)"), "nt", false)
        end)
        return true
      end,
    })
  end
end, {})

-- my.command.proxy.create("global", function(cmd_info)
--   my.var.set("in_global_cmd", true)
--   vim.api.nvim_cmd(cmd_info)
--   my.var.set("in_global_cmd", nil)
-- end)

--- @param cmd string
local function cmd_to_reg(cmd)
  if vim.v.register ~= "+" then
    local output = vim.api.nvim_exec2(cmd, { output = true }).output
    vim.fn.setreg(vim.v.register, output)
  else
    vim.api.nvim_exec2(cmd)
  end
end

my.command.create("buffers", function(ev)
  cmd_to_reg(ev.origin_name .. (ev.bang and "!" or ""))
end, { bang = true, bar = true })

my.command.create("ls", function(ev)
  cmd_to_reg(ev.origin_name .. (ev.bang and "!" or ""))
end, { bang = true, bar = true })

my.command.create("pwd", function(ev)
  local register = vim.v.register
  if register ~= "+" then
    local output = vim.api.nvim_exec2(ev.origin_name, { output = true }).output
    vim.fn.setreg(register, output)
  end
  if not ev.bang then
    vim.api.nvim_exec2(ev.origin_name)
    return
  end
  echo_cwd(register ~= "+" and register)
end, { bang = true, bar = true })

-- my.command.create("close", function(ev)
--   -- if cmd_info.count == 0 then
--   --   --
--   -- else
--     -- vim.api.nvim_cmd(vim.api.nvim_parse_cmd(ev.cmdline))
--   -- end
-- end)

-- my.command.proxy.create("delete", function(cmd_info)
--   if cmd_info.count == 0 then
--     --
--   else
--     vim.api.nvim_cmd(cmd_info)
--   end
-- end)

-- my.command.proxy.create("cnext", function(cmd_info)
--   if cmd_info.count == 0 then
--     --
--   else
--     vim.api.nvim_cmd(cmd_info)
--   end
-- end)
--
-- my.command.proxy.create("cprevious", function(cmd_info)
--   if cmd_info.count == 0 then
--     --
--   else
--     vim.api.nvim_cmd(cmd_info)
--   end
-- end)

my.command.create("CmdwinClose", function(ev)
  if not vim.list_contains({ ":", "?", "/", "" }, ev.args) then
    vim.notify("unknown cmdwin type", vim.log.levels.ERROR)
    return
  end
  my.cmdwin.close({
    type = ev.args ~= "" and ev.args or nil,
  })
end, {
  nargs = "?",
  complete = function()
    return { ":", "?", "/" }
  end,
})

-- vim.api.nvim_create_user_command("LineConcatInput", function()
--   require("custom.plugins.line-concat").line_concat({
--     trim_blank = false,
--     input = true,
--   })
--   vim.api.nvim_feedkeys("g@", "n", false)
-- end, {
--   range = true,
-- })

-- vim.api.nvim_create_user_command("CodeActions", function()
--   local params = vim.lsp.util.make_range_params(0, "utf-8")
--   params.context = { diagnostics = vim.lsp.diagnostic.get_line_diagnostics() }
--   vim.lsp.buf_request_all(0, "textDocument/codeAction", params, function(results)
--     vim.print(results)
--   end)
-- end, {})

-- vim.api.nvim_create_user_command("Bufcall", function(args)
--   local command = table.remove(args.fargs, #args.fargs)
--   for _, farg in ipairs(args.fargs) do
--     vim.api.nvim_buf_call(
--       ---@diagnostic disable-next-line: param-type-mismatch
--       tonumber(farg),
--       function()
--         vim.cmd(command)
--       end
--     )
--   end
-- end, {
--   nargs = "*",
--   complete = function()
--     local completions = {}
--     for _, cmd in ipairs(vim.fn.getcompletion("", "buffer")) do
--       table.insert(completions, cmd)
--     end
--     for _, cmd in ipairs(vim.fn.getcompletion("", "command")) do
--       table.insert(completions, cmd)
--     end
--     return completions
--   end,
-- })
