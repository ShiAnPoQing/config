--- @see ui2
--- @see messagesopt
require("vim._core.ui2").enable({
  enable = true, -- Whether to enable or disable the UI.
  msg = { -- Options related to the message module.
    ---@type string|table<string, 'cmd'|'msg'|'pager'> Default message target
    ---or table mapping |ui-messages| kinds, triggers and IDs to a target.
    ---Table keys are are matched as a Lua pattern to the message ID. 'default'
    ---mapping applies to any omitted kind: { default = 'cmd', progress = 'msg' }.
    targets = { default = "cmd", progress = "msg" },
    dialog = { -- Options related to dialog window.
      height = 0.5, -- Maximum height.
    },
    msg = { -- Options related to msg window.
      height = 0.5, -- Maximum height.
    },
    pager = { -- Options related to message window.
      height = 0.999, -- Maximum height.
    },
  },
})

-- vim.api.nvim_create_autocmd("LspAttach", {
--   callback = function(ev)
--     local client = vim.lsp.get_client_by_id(ev.data.client_id)
--     vim.api.nvim_echo({ { "[" }, { client.name }, { "] Attached" } }, true, {})
--   end,
-- })
--
-- vim.api.nvim_create_autocmd("LspProgress", {
--   callback = function(ev)
--     local value = ev.data.params.value
--     local client = vim.lsp.get_client_by_id(ev.data.client_id)
--     local status = vim.lsp.status()
--
--     if value.kind == "begin" then
--       id = vim.api.nvim_echo({ { "[" }, { client.name }, { "] " }, { value.title } }, true, {})
--     elseif value.kind == "end" then
--       vim.api.nvim_echo({ { "[" }, { client.name }, { "]" }, { value.title } }, true, {})
--     end
--   end,
-- })
--
-- -- local function test()
-- --   local cursor = vim.api.nvim_win_get_cursor(0)
-- --   local prev_cursor = cursor
-- --   local next_cursor = cursor
-- --   local scrolled
-- --   local stop
-- --   local wininfo = vim.fn.getwininfo(vim.api.nvim_get_current_win())[1]
-- --   local s = cursor[1] - wininfo.topline
-- --
-- --   vim.api.nvim_create_autocmd({ "CursorMoved", "InsertEnter" }, {
-- --     callback = function()
-- --       if stop then
-- --         stop = false
-- --         return
-- --       end
-- --       local current_cursor = vim.api.nvim_win_get_cursor(0)
-- --       local offset = current_cursor[1] - prev_cursor[1]
-- --       next_cursor = current_cursor
-- --       if offset > 0 then
-- --         scrolled = true
-- --         vim.api.nvim_feedkeys(
-- --           vim.api.nvim_replace_termcodes(math.abs(offset) .. "<C-e>", true, false, true),
-- --           "nx",
-- --           false
-- --         )
-- --       elseif offset < 0 then
-- --         scrolled = true
-- --         vim.api.nvim_feedkeys(
-- --           vim.api.nvim_replace_termcodes(math.abs(offset) .. "<C-y>", true, false, true),
-- --           "nx",
-- --           false
-- --         )
-- --       end
-- --     end,
-- --   })
-- --
-- --   vim.api.nvim_create_autocmd("WinScrolled", {
-- --     callback = function()
-- --       local e = vim.v.event
-- --       vim.print(e)
-- --       if e.all.topline == 0 then
-- --         return
-- --       end
-- --
-- --       local win = vim.api.nvim_get_current_win()
-- --       if scrolled then
-- --         scrolled = false
-- --         prev_cursor = next_cursor
-- --       else
-- --         -- local scroll = e[tostring(win)].topline
-- --         -- local wininfo = vim.fn.getwininfo(vim.api.nvim_get_current_win())[1]
-- --         -- local cursor = vim.api.nvim_win_get_cursor(0)
-- --         -- if cursor[1] - wininfo.topline == s then
-- --         --   return
-- --         -- end
-- --         --
-- --         -- if scroll > 0 then
-- --         --   stop = true
-- --         --   vim.api.nvim_win_set_cursor(0, { wininfo.topline + s, 0 })
-- --         --   prev_cursor = { wininfo.topline + s, 0 }
-- --         -- elseif scroll < 0 then
-- --         --   stop = true
-- --         --   vim.api.nvim_win_set_cursor(0, { wininfo.topline + s, 0 })
-- --         --   prev_cursor = { wininfo.topline + s, 0 }
-- --         -- end
-- --       end
-- --     end,
-- --   })
-- -- end
--
-- -- local utils = require("utils.mark")
--
-- -- vim.api.nvim_create_autocmd("LspAttach", {
-- --   callback = function(ev)
-- --     vim.lsp.completion.enable(true, ev.data.client_id, ev.buf, {
-- --       autocomplete = false,
-- --       -- convert = function(item)
-- --       --   local menu = item.detail or ""
-- --       --   return { abbr = item.label, word = item.label, menu = menu, info = "# nihoa" }
-- --       -- end,
-- --
-- --     })
-- --   end,
-- -- })
--
-- return {
--   ["<leader>2"] = {
--     function() end,
--     "n",
--   },
--   ["<leader>3"] = {
--     function() end,
--     "n",
--   },
--   ["<leader>4"] = {
--     function() end,
--     "n",
--   },
--   ["<leader>5"] = {
--     function() end,
--     "n",
--   },
--   ["<leader>6"] = {
--     function() end,
--     "n",
--   },
--   ["<leader>9"] = {
--     function() end,
--     "n",
--   },
--   ["<leader>8"] = {
--     ":move '>+1<CR>gv",
--     "x",
--   },
--   ["<M-7>"] = {
--     function()
--       vim.cmd.stopinsert()
--       vim.schedule(function()
--         local cursor = vim.api.nvim_win_get_cursor(0)
--         vim.api.nvim_feedkeys("e", "nx", false)
--         local cursor2 = vim.api.nvim_win_get_cursor(0)
--         local offset
--         if cursor2[2] > cursor[2] then
--           offset = cursor2[2] - cursor[2]
--         end
--         -- vim.schedule(function()
--         vim.cmd.startinsert()
--         vim.schedule(function()
--           local s = "<right>"
--           s = s:rep(offset)
--           vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(s, true, false, true), "n", false)
--         end)
--         -- end)
--       end)
--       -- vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<C-\\><C-n>", true, false, true), "nx", false)
--     end,
--     "t",
--   },
--   ["<leader><leader>z"] = {
--     function()
--       -- 获取当前 buffer 的 parser
--       local parser = vim.treesitter.get_parser(0)
--
--       -- 取第一个 tree
--       local tree = parser:parse()[1]
--       local root = tree:root()
--
--       -- 获取光标位置
--       local row, col = unpack(vim.api.nvim_win_get_cursor(0))
--       row = row - 1 -- 0-based
--
--       -- 找到光标所在的 node
--       local node = root:named_descendant_for_range(row, col, row, col)
--
--       vim.print("node type:", node:type())
--
--       while node do
--         local t = node:type()
--         if t == "function_declaration" or t == "method_declaration" then
--           break
--         end
--         node = node:parent()
--       end
--
--       vim.print("node type:", node:type())
--
--       -- local client = vim.lsp.get_clients({ bufnr = 0 })[1]
--       --
--       -- if not client:supports_method("textDocument/prepareCallHierarchy") then
--       --   vim.notify("textDocument/prepareCallHierarchy not supported", vim.log.levels.WARN)
--       --   return
--       -- end
--       --
--       -- local params = vim.lsp.util.make_position_params(0, "utf-8")
--       --
--       -- vim.lsp.buf_request(0, "textDocument/prepareCallHierarchy", params, function(err, result, ctx, _)
--       --   if err then
--       --     vim.notify("prepareCallHierarchy error: " .. err.message, vim.log.levels.ERROR)
--       --     return
--       --   end
--       --   if not result or vim.tbl_isempty(result) then
--       --     vim.notify("No call hierarchy item found", vim.log.levels.WARN)
--       --     return
--       --   end
--       --   local item = result[1]
--       --
--       --   if not item.data then
--       --     return
--       --   end
--       --
--       --   vim.lsp.buf_request(0, "callHierarchy/incomingCalls", { item = item }, function(err2, result2, ctx2, _)
--       --     if err2 then
--       --       return
--       --     end
--       --     vim.print(result2)
--       --     vim.print("------------------")
--       --   end)
--       -- end)
--     end,
--     "n",
--   },
--   -- ["="] = { "+", "n" },
--   -- ["+"] = { "jg_", "n" },
--   -- ["_"] = { "kg_", "n" },
--   -- ["s"] = { "<nop>", "n" },
--   -- ["sk"] = { "-", "n" },
--   -- ["sj"] = { "+", "n" },
--   -- ["t"] = { "f", { "n", "x", "o" } },
--   -- ["f"] = { "d", { "n", "x", "o" } },
--   -- ["dk"] = { "kg_", "n" },
--   -- ["dj"] = { "jg_", "n" },
--   -- ["sh"] = { "6zl", "n" },
--   -- ["sl"] = { "6zh", "n" },
--   -- ["ssh"] = { "", "n" },
--   -- ["dl"] = { "g_", "n" },
--   -- ["ddl"] = { "$", "n" },
--   -- ["s"] = { "i", { "n", "x" } },
--   -- ["d"] = { "a", { "n", "x" } },
--   -- --
--   -- ["w"] = { "b", { "n", "x" } },
--   -- ["e"] = { "ge", { "n", "x" } },
--   -- ["i"] = { "w", { "n", "x" } },
--   -- ["o"] = { "e", { "n", "x" } },
--   -- ["<M-w>"] = { "bi", "n" },
--   -- ["<M-e>"] = { "gea", "n" },
--   -- ["<M-i>"] = { "wi", "n" },
--   -- ["<M-o>"] = { "ea", "n" },
--
--   -- ["so"] = { "w", "n" },
--   -- ["si"] = { "b", "n" },
--   -- ["do"] = { "e", "n" },
--   -- ["di"] = { "ge", "n" },
--
--   -- ["<S-Space>"] = {
--   --   function()
--   --     print("vim")
--   --   end,
--   --   "n",
--   -- },
--   -- [";2"] = {
--   --   function()
--   --     vim.fn.win_splitmove(1000, 1007, {
--   --       vertical = true,
--   --       rightbelow = true,
--   --     })
--   --   end,
--   --   "n",
--   ["<M-w>"] = {
--     function()
--       local function taglist_to_qf(tagname)
--         local tags = vim.fn.taglist(tagname)
--         if #tags == 0 then
--           vim.api.nvim_echo({ { "No tags found for " .. tagname, "WarningMsg" } }, true, {})
--           return
--         end
--
--         local qf_items = {}
--
--         for _, t in ipairs(tags) do
--           -- 从 cmd 提取行列信息: "/\%336l\%10c/"
--           local lnum, col = t.cmd:match("\\%%(%d+)l\\%%(%d+)c")
--           lnum = tonumber(lnum) or 1
--           col = tonumber(col) or 0
--
--           table.insert(qf_items, {
--             filename = t.filename,
--             lnum = lnum,
--             col = col,
--             text = t.name,
--           })
--         end
--
--         -- 设置 quickfix list 并跳到第一个条目
--         vim.fn.setqflist(qf_items, "r")
--         vim.cmd("cfirst")
--         print("Quickfix list populated with " .. #qf_items .. " matches for tag: " .. tagname)
--       end
--       taglist_to_qf("tags")
--     end,
--     "n",
--   },
-- }
--
-- -- -- 获取光标下变量的引用
-- -- local function highlight_references()
-- --   local params = vim.lsp.util.make_position_params(nil, "utf-16")
-- --   -- vim.print(params)
-- --   params.context = params.context or { includeDeclaration = true }
-- --   vim.lsp.buf_request(0, "textDocument/references", params, function(err, result, ctx, _)
-- --     vim.print(err)
-- --     if err or not result then
-- --       return
-- --     end
-- --     vim.print(result)
-- --
-- --     -- -- 清除之前的高亮
-- --     -- vim.api.nvim_buf_clear_namespace(0, ns_id, 0, -1)
-- --     --
-- --     -- for _, loc in ipairs(result) do
-- --     -- end
-- --   end)
-- -- end
--
-- -- vim.api.nvim_create_autocmd("CursorMoved", {
-- --   callback = highlight_references,
-- -- })
--
-- -- return {
-- --   border1 = { "╔", "═", "╗", "║", "╝", "═", "╚", "║" },
-- --   fancy = {
-- --     { "🭽", "FloatBorder" },
-- --     { "▔", "FloatBorder" },
-- --     { "🭾", "FloatBorder" },
-- --     { "▕", "FloatBorder" },
-- --     { "🭿", "FloatBorder" },
-- --     { "▁", "FloatBorder" },
-- --     { "🭼", "FloatBorder" },
-- --     { "▏", "FloatBorder" },
-- --   },
-- --   dashed = {
-- --     { "┄", "FloatBorder" },
-- --     { "┄", "FloatBorder" },
-- --     { "┄", "FloatBorder" },
-- --     { "┆", "FloatBorder" },
-- --     { "┄", "FloatBorder" },
-- --     { "┄", "FloatBorder" },
-- --     { "┄", "FloatBorder" },
-- --     { "┆", "FloatBorder" },
-- --   },
-- --   -- 简单边框
-- --   simple = {
-- --     { "+", "FloatBorder" },
-- --     { "-", "FloatBorder" },
-- --     { "+", "FloatBorder" },
-- --     { "|", "FloatBorder" },
-- --     { "+", "FloatBorder" },
-- --     { "-", "FloatBorder" },
-- --     { "+", "FloatBorder" },
-- --     { "|", "FloatBorder" },
-- --   },
-- --
-- --   -- 粗边框
-- --   bold = {
-- --     { "▄", "FloatBorder" },
-- --     { "▄", "FloatBorder" },
-- --     { "▄", "FloatBorder" },
-- --     { "█", "FloatBorder" },
-- --     { "▀", "FloatBorder" },
-- --     { "▀", "FloatBorder" },
-- --     { "▀", "FloatBorder" },
-- --     { "█", "FloatBorder" },
-- --   },
-- --   -- 点线边框
-- --   dotted = {
-- --     { "·", "FloatBorder" },
-- --     { "·", "FloatBorder" },
-- --     { "·", "FloatBorder" },
-- --     { "·", "FloatBorder" },
-- --     { "·", "FloatBorder" },
-- --     { "·", "FloatBorder" },
-- --     { "·", "FloatBorder" },
-- --     { "·", "FloatBorder" },
-- --   },
-- --   -- 圆角边框
-- --   rounded = {
-- --     { "╭", "FloatBorder" },
-- --     { "─", "FloatBorder" },
-- --     { "╮", "FloatBorder" },
-- --     { "│", "FloatBorder" },
-- --     { "╯", "FloatBorder" },
-- --     { "─", "FloatBorder" },
-- --     { "╰", "FloatBorder" },
-- --     { "│", "FloatBorder" },
-- --   },
-- --
-- --   -- 实心边框
-- --   solid = {
-- --     { "█", "Normal" },
-- --     { "█", "Normal" },
-- --     { "█", "Normal" },
-- --     { "█", "Normal" },
-- --     { "█", "Normal" },
-- --     { "█", "Normal" },
-- --     { "█", "Normal" },
-- --     { "█", "Normal" },
-- --   },
-- --
-- --   border2 = {
-- --     { "┌", "Normal" },
-- --     { "─", "Normal" },
-- --     { "┐", "Normal" },
-- --     { "│", "Normal" },
-- --     { "┘", "Normal" },
-- --     { "─", "Normal" },
-- --     { "└", "Normal" },
-- --     { "│", "Normal" },
-- --   },
-- -- }
--
-- -- -- When you do joins with J it will keep your cursor at the beginning instead of at the end
-- -- vim.keymap.set("n", "J", "mzJ`z")
--
-- -- -- Replaces the word I'm currently on, opens a terminal so that I start typing the new word
-- -- -- It replaces the word globally across the entire file
-- -- vim.keymap.set(
-- --   "n",
-- --   "<leader>su",
-- --   [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]],
-- --   { desc = "[P]Replace word I'm currently on GLOBALLY" }
-- -- )
--
-- -- -- Replaces the current word with the same word in uppercase, globally
-- -- vim.keymap.set(
-- --   "n",
-- --   "<leader>sU",
-- --   [[:%s/\<<C-r><C-w>\>/<C-r>=toupper(expand('<cword>'))<CR>/gI<Left><Left><Left>]],
-- --   { desc = "[P]GLOBALLY replace word I'm on with UPPERCASE" }
-- -- )
-- --
-- -- -- Replaces the current word with the same word in lowercase, globally
-- -- vim.keymap.set(
-- --   "n",
-- --   "<leader>sL",
-- --   [[:%s/\<<C-r><C-w>\>/<C-r>=tolower(expand('<cword>'))<CR>/gI<Left><Left><Left>]],
-- --   { desc = "[P]GLOBALLY replace word I'm on with lowercase" }
-- -- )
--
-- -- -- Toggle executable permission on current file, previously I had 2 keymaps, to
-- -- -- add or remove exec permissions, now it's a toggle using the same keymap
-- -- vim.keymap.set("n", "<leader>fx", function()
-- --   local file = vim.fn.expand("%")
-- --   local perms = vim.fn.getfperm(file)
-- --   local is_executable = string.match(perms, "x", -1) ~= nil
-- --   local escaped_file = vim.fn.shellescape(file)
-- --   if is_executable then
-- --     vim.cmd("silent !chmod -x " .. escaped_file)
-- -- vim.notify("Removed executable permission", vim.log.levels.INFO)
-- --   else
-- --     vim.cmd("silent !chmod +x " .. escaped_file)
-- --     vim.notify("Added executable permission", vim.log.levels.INFO)
-- --   end
-- -- end, { desc = "Toggle executable permission" })
-- --
-- vim.api.nvim_set_hl(0, "Normal", {
--   bg = "#282828",
--   fg = "#999999",
-- })
-- --
-- vim.api.nvim_set_hl(0, "String", {
--   fg = "#b0a37e",
-- })
-- --
-- vim.api.nvim_set_hl(0, "@variable", {
--   fg = "#a9a489",
-- })
--
-- vim.api.nvim_set_hl(0, "Function", {
--   fg = "#b07e7e",
-- })
-- --
-- vim.api.nvim_set_hl(0, "@keyword", {
--   fg = "#9f7eb0",
-- })
--
-- vim.api.nvim_set_hl(0, "@keyword.function", {
--   fg = "#9489a9",
-- })
-- --
-- -- vim.api.nvim_set_hl(0, "@property", {
-- --   fg = "#816e8c",
-- -- })
-- --
-- -- vim.api.nvim_set_hl(0, "@punctuation.bracket", {
-- --   fg = "#808080",
-- -- })
-- --

-- vim.api.nvim_buf_attach(self.buf, false, {
--   on_bytes = function(
--     _,
--     buf,
--     _,
--     start_row,
--     start_col,
--     start_byte,
--     old_end_row,
--     old_end_col,
--     old_end_byte,
--     new_end_row,
--     new_end_col,
--     new_end_byte
--   )
--     local removed_line = old_end_row - start_row
--     local added_line = new_end_row - start_row
--   end,
--   on_lines = function(_, buf, _, first, last, new_last, _)
--     local removed = last - first
--     local added = new_last - first
--
--     if removed > 0 then
--       return
--     end
--
--     if added > 0 then
--       return
--     end
--     print("range:", first, last, "->", new_last)
--     print("removed:", removed)
--   end,
-- })
-- do
-- Visual cancel Cursor back
-- local in_visual_mode
-- local changed_tick
-- local cursor
-- vim.api.nvim_create_autocmd("ModeChanged", {
--   callback = function(ev)
--     local from, to = unpack(vim.split(ev.match, ":"))
--     if not in_visual_mode then
--       if vim.list_contains({ "V", "v", "" }, to) and from == "n" then
--         in_visual_mode = true
--         changed_tick = vim.api.nvim_buf_get_changedtick(0)
--         cursor = vim.api.nvim_win_get_cursor(0)
--       end
--       return
--     end
--
--     if ev.match == "v:V" or ev.match == "V:v" then
--       return
--     end
--     if
--       vim.list_contains({ "V", "v", "" }, from)
--       and to == "n"
--       and changed_tick == vim.api.nvim_buf_get_changedtick(0)
--     then
--       pcall(vim.api.nvim_win_set_cursor, 0, cursor)
--     end
--     cursor = nil
--     in_visual_mode = nil
--     changed_tick = nil
--   end,
-- })
-- do
--   -- Set the SRGB color of all other cursors. Needs to be done manually if your
--   -- terminal implements the kitty multiple-cursors protocol
--   -- TODO: reset the colors when leaving nvim
--   -- See https://github.com/neovim/neovim/issues/41603
--   vim.api.nvim_create_autocmd("UIEnter", {
--     callback = function()
--       vim.api.nvim_ui_send("\027[>40;2:170:170:170 q")
--     end,
--   })
-- end
-- end

do
  local ns = vim.api.nvim_create_namespace("my.count")
  vim.on_key(function(_, t)
    local typed = vim.fn.keytrans(t)
    if typed:sub(-4) == "<F5>" then
      if vim.v.count > 0 and vim.api.nvim_get_mode().mode == "n" then
        local count = vim.v.count - 1
        vim.api.nvim_feedkeys(vim.keycode("<F2>"), "n", false)
        if count ~= 0 then
          vim.schedule(function()
            vim.api.nvim_feedkeys(tostring(count), "n", false)
          end)
        end
        return ""
      end
    end
    if typed:sub(-4) == "<F6>" then
      if vim.v.count > 0 and vim.api.nvim_get_mode().mode == "n" then
        local count = vim.v.count + 1
        vim.api.nvim_feedkeys(vim.keycode("<F2>"), "n", false)
        if count ~= 0 then
          vim.schedule(function()
            vim.api.nvim_feedkeys(tostring(count), "n", false)
          end)
        end
        return ""
      end
    end
  end, ns)
end

do
  --- <BS>:
  --- EXPECT:
  ---   1. 按键序列等待状态，回退已输入的按键
  ---   2. 计数序列等待状态，回退已输入的数字
  ---   3. 寄存器序列等待状态，回退已输入的按键
  ---   4. 否则，回退原始映射
  ---   5. 上述应当只在非脚本输入工作，不得影响脚本输入
  --- FEASIBLE:
  ---   ✓ EXPECT 1 on_key → typed end with <BS>
  ---   ✓ EXPECT 2 on_key → vim.v.count
  ---   ✓ EXPECT 3 showcmd → keys
  ---   ✓ EXPECT 4 none of the above
  ---   ✓ EXPECT 5 key == typed == <bs> → 脚本输入
  --- LIMITS:
  ---     EXPECT 1: 用户某些映射也可能以 <bs> 结尾，必须进行手动排除
  ---              (不确定 `nvim_get_keymap` 会不会导致性能问题，至少我的 keymaps 特别多，频繁访问不太友好)
  ---     EXPECT 2: 是否稳定尚未可知
  ---     EXPECT 3: showcmd 是否稳定尚未可知
  ---     EXPECT 5: 1. 意味着 <bs> 永远需要 remap
  ---               2. 意味着 feedkeys(<bs>, m) 永远不会逃离，除非手动关闭
  ---               2. 也意味着用户可以任意破坏 <bs> remap，(意味着不必要的 <bs> 是否是原本 remap 的检查??)
  --   local register_keys
  --   --- 防止 <bs> 释放 register_keys，以便于 <bs> 的 on_key callback 执行时能捕获 register_keys
  --   --- 因此晚一次释放
  --   local release_count = 0
  --   vim.ui_attach(vim.api.nvim_create_namespace("my_showcmd_watcher"), { ext_messages = true }, function(event, ...)
  --     if event == "msg_showcmd" then
  --       local content = ...
  --       local text = content[1] and content[1][2] or ""
  --       if vim.startswith(text, '"') then
  --         register_keys = text
  --       else
  --         release_count = release_count + 1
  --         if release_count == 2 then
  --           register_keys = nil
  --           release_count = 0
  --         end
  --       end
  --     end
  --   end)
  --   local ns = vim.api.nvim_create_namespace("my.bs")
  --   vim.on_key(function(_, t)
  --     local typed = vim.fn.keytrans(t)
  --     if typed:sub(-4) ~= "<BS>" then
  --       return
  --     end
  --     if #typed <= 4 then
  --       if vim.v.count > 0 then
  --         local count = tostring(vim.v.count):sub(1, -2)
  --         vim.api.nvim_feedkeys(vim.keycode("<F2>"), "n", false)
  --         if count ~= "" then
  --           vim.schedule(function()
  --             vim.api.nvim_feedkeys(count, "n", false)
  --           end)
  --         end
  --         return ""
  --       end
  --       if register_keys ~= nil then
  --         vim.api.nvim_feedkeys(vim.keycode("<F2>"), "n", false)
  --         local reg = register_keys
  --         if reg:sub(1, -2) == "" then
  --           -- clear register_keys
  --           -- 因为 <bs> 已将 register_keys 全部消费
  --           -- 不释放，后续 <bs> 依旧认为 register_keys 还有
  --           register_keys = nil
  --           release_count = 0
  --           return
  --         end
  --         vim.schedule(function()
  --           vim.api.nvim_feedkeys(reg:sub(1, -2), "n", false)
  --         end)
  --         return ""
  --       end
  --       return
  --     end
  --     local _, chords = vim.keycode(typed:sub(0, -5), true)
  --     chords = vim.list_slice(chords or {}, 2)
  --     for _, chord in ipairs(chords or {}) do
  --       vim.api.nvim_feedkeys(chord.key, "mt", false)
  --     end
  --     return ""
  --   end, ns)
end

do
  -- builtin <Esc>/<C-c>: <Esc>/<C-c> will interrupt the current mapping, and do <esc> command
  --                      In visual mode: If it is waiting for the user to press a key.
  --                                      press <Esc>/<C-c> will exit visual mode, and do <esc> command.
  -- better <Esc>: If it is waiting for the user to press a key.
  --               <Esc> use to interrupt the current mapping, but not do <esc> command

  -- make sure <esc> is a mapping
  vim.keymap.set("n", "<esc>", function() end, { nowait = true })
  local ns = vim.api.nvim_create_namespace("my.esc")
  vim.on_key(function(k, t)
    local typed = vim.keycode(t)

    if #typed > 1 then
      if vim.fn.keytrans(typed) == "0<Esc>" then
        return
      end
      if vim.fn.keytrans(typed:sub(-1)) == "<Esc>" then
        return ""
      end
    end

    -- only case mapping <esc>, not <esc> command
    -- so <esc> must be a mapping
    if vim.fn.keytrans(typed) == "<Esc>" and vim.fn.keytrans(k) ~= "<Esc>" then
      local count = vim.v.count
      if count == 0 then
        if my.multicursor.active() then
          my.multicursor.clear(0, 0, -1)
          return
        end
        vim.o.hlsearch = not vim.o.hlsearch
        return
      end
      if count == 1 then
        vim.o.hlsearch = not vim.o.hlsearch
      end
      return
    end
  end, ns)
end

-- vim.keymap.set("n", "m/", function()
--   local ns = vim.api.nvim_create_namespace("my.search")
--   vim.on_key(function(key)
--     local input = vim.fn.keytrans(key)
--     if input == "<CR>" then
--       vim.schedule(function()
--         vim.on_key(nil, ns)
--         local pattern = vim.fn.getreg("/")
--         local cursor = vim.api.nvim_win_get_cursor(0)
--         local regex = vim.regex(pattern)
--         local total = vim.api.nvim_buf_line_count(0)
--         local matches = {}
--         local buf = vim.api.nvim_get_current_buf()
--         for i = 1, total do
--           local start_pos = 0
--           while true do
--             local start, end_ = regex:match_line(buf, i - 1, start_pos)
--             if not start or not end_ or (start == 0 and end_ == 0) then
--               break
--             end
--             table.insert(matches, { line = i, col = start + start_pos, end_col = end_ + start_pos })
--             start_pos = start_pos + end_
--           end
--         end
--         for _, m in ipairs(matches) do
--           if m.line == cursor[1] and m.col == cursor[2] then
--           else
--             vim.api.nvim_buf_set_extmark(0, my.multicursor.ns, m.line - 1, m.col, {})
--           end
--         end
--         vim.bo.follow = true
--       end)
--     end
--   end, ns)
--   vim.api.nvim_feedkeys("/", "n", true)
-- end)
-- do
--   -- --- @type integer
--   -- local curr_id
--   -- local ns_id = vim.api.nvim_create_namespace("my.atom.motion")
--   -- local Atom = my.atom[ns_id]
--   -- my.atom.on("AtomBefore", function()
--   --   curr_id = Atom.create({
--   --     filter = function(atom)
--   --       return atom.data.type == "motion"
--   --     end,
--   --   })
--   --   Atom[curr_id].start()
--   -- end)
--   -- my.atom.on("AtomAfter", function()
--   --   Atom[curr_id].stop()
--   --   if #Atom[curr_id].get() == 0 then
--   --     Atom[curr_id].del()
--   --   end
--   -- end)
-- end
--
-- do
--   -- --- @type integer
--   -- local curr_id
--   -- local ns_id = vim.api.nvim_create_namespace("my.atom.insert")
--   -- local Atom = my.atom[ns_id]
--   -- my.atom.on("AtomBefore", function()
--   --   curr_id = Atom.create({
--   --     filter = function(atom)
--   --       return atom.data.type == "insert"
--   --     end,
--   --   })
--   --   Atom[curr_id].start()
--   -- end)
--   -- my.atom.on("AtomAfter", function()
--   --   Atom[curr_id].stop()
--   --   if #Atom[curr_id].get() == 0 then
--   --     Atom[curr_id].del()
--   --   end
--   -- end)
-- end
--
-- -- do
-- --   vim.keymap.set("n", ";.", function()
-- --     local capturer = my.atom.capturer()
-- --     capturer:start()
-- --     vim.api.nvim_feedkeys("ddgg", "n", false)
-- --     capturer:stop(function(capture)
-- --       vim.print(capture)
-- --     end)
-- --     local id1 = vim.api.nvim_create_autocmd("User", {
-- --       pattern = "CmdAtomBefore",
-- --       callback = function(ev)
-- --         vim.print("hao")
-- --       end,
-- --     })
-- --     local id2 = vim.api.nvim_create_autocmd("User", {
-- --       pattern = "CmdAtomAfter",
-- --       callback = function(ev)
-- --
-- --       end
-- --     })
-- --   end)
-- -- end
--
-- -- vim.defer_fn(function()
-- --   local Window1 = my.ui.Window({
-- --     size = { width = 20, height = 10 },
-- --   })
-- --   local Window2 = my.ui.Window({
-- --     size = { width = 20, height = 10 },
-- --   })
-- --   local Box = my.ui.Box({ Window1, Window2 }, { dir = "col", size = { width = 40, height = 20 } })
-- --   my.ui.editor:place(Box, {
-- --     row = 0,
-- --     col = 0,
-- --   })
-- -- end, 2000)

local api = vim.api

local progress = {}
-- { "⣾", "⣽", "⣻", "⢿", "⡿", "⣟", "⣯", "⣷" },
-- { "◐", "◓", "◑", "◒" },
-- { "|", "/", "-", "\\" },
-- { ".", "..", "...", "....", ".....", "....", "...", ".." },
-- { "[=   ]", "[==  ]", "[=== ]", "[ ===]", "[  ==]", "[   =]" },
-- { "▖", "▘", "▝", "▗" },
-- { "⠁", "⠂", "⠄", "⡀", "⢀", "⠠", "⠐", "⠈" },
-- { "⢄", "⢂", "⢁", "⡁", "⡈", "⡐", "⡠" },
-- { "·", "•", "●", "•" },
-- { "▁", "▂", "▃", "▄", "▅", "▆", "▇", "█", "▇", "▆", "▅", "▄", "▃", "▂" },
-- { "▏", "▎", "▍", "▌", "▋", "▊", "▉", "█", "▉", "▊", "▋", "▌", "▍", "▎" },
-- { "🌑", "🌒", "🌓", "🌔", "🌕", "🌖", "🌗", "🌘" },
-- { "⠋", "⠙", "⠹", "⠸", "⠼", "⠴", "⠦", "⠧", "⠇", "⠏" },

-- 方案 2：同步旋转带
-- "⠋⠙", "⠙⠹", "⠹⠸", "⠸⠼", "⠼⠴", "⠴⠦", "⠦⠧", "⠧⠇", "⠇⠏", "⠏⠋",

-- { "🌍", "🌎", "🌏" },
-- { "🕛", "🕐", "🕑", "🕒", "🕓", "🕔", "🕕", "🕖", "🕗", "🕘", "🕙", "🕚" },
-- { "⏳", "⌛", "⏳", "⌛" },
local spinner = {
  -- "▰▱▱▱▱▱▱",
  -- "▰▰▱▱▱▱▱",
  -- "▰▰▰▱▱▱▱",
  -- "▰▰▰▰▱▱▱",
  -- "▰▰▰▰▰▱▱",
  -- "▰▰▰▰▰▰▱",
  -- "▰▰▰▰▰▰▰",
  -- "⣎⣹",
  -- "⣇⣹",
  -- "⣏⣸",
  -- "⣏⣱",
  -- "⣏⣩",
  -- "⣏⣙",
  -- "⣏⡹",
  -- "⣏⢹",
  -- "⡏⣹",
  -- "⢏⣹",
  -- "⣋⣹",
  -- "⣍⣹",
  -- "⣎⣹",
  -- "⣇⣹",
  -- "⣏⣸",
  -- "⣏⣱",
  -- "⣏⣩",
  -- "⣏⣙",
  -- "⣏⡹",
  -- "⣏⢹",
  -- "⡏⣹",
  -- "⢏⣹",
  -- "⣋⣹",
  -- "⣍⣹",
  -- "⢆⡱",
  -- "⢎⡰",
  -- "⢎⡡",
  -- "⢎⡑",
  -- "⢎⠱",
  -- "⠎⡱",
  -- "⢊⡱",
  -- "⢌⡱",
  "⢬⡷",
  "⢦⡷",
  "⢾⡴",
  "⢾⡥",
  "⢾⡓",
  "⢾⠳",
  "⠞⡷",
  "⢚⡷",
}
--"⢌⡱", "⢆⡱", "⢎⡰", "⢎⡡", "⢎⡑", "⢎⠱", "⠎⡱", "⢊⡱",
--"⢬⡷", "⢦⡷", "⢾⡴", "⢾⡥", "⢾⡓", "⢾⠳", "⠞⡷", "⢚⡷",
-- local spinner = { "▁", "▂", "▃", "▄", "▅", "▆", "▇", "█", "▇", "▆", "▅", "▄", "▃", "▂" }
-- local spinner = { "[=   ]", "[==  ]", "[=== ]", "[ ===]", "[  ==]", "[   =]" }

local function get_key(client_id, token)
  return ("%d:%s"):format(client_id, tostring(token))
end

local index = 0
local function update(item, done)
  index = index % #spinner + 1
  local icon = spinner[index]
  if done then
    icon = "⢾⡷"
  end
  local progress_message = {
    kind = "progress",
    title = "▌" .. icon .. " " .. item.title,
    percent = item.percentage,
    source = item.client,
    status = item.status,
  }

  if item.id then
    progress_message.id = item.id
  end

  item.id = api.nvim_echo({ { (item.message or item.title or ""), "Error" } }, false, progress_message)
end

api.nvim_create_autocmd("LspProgress", {
  callback = function(ev)
    local client_id = ev.data.client_id
    local params = ev.data.params
    local value = params.value

    if type(value) ~= "table" then
      return
    end

    local key = get_key(client_id, params.token)
    local client = vim.lsp.get_client_by_id(client_id)

    if value.kind == "end" then
      local item = progress[key]

      if item then
        item.status = "success"
        item.percentage = 100
        item.message = value.message or "Done"
        update(item, true)
        progress[key] = nil
      end

      return
    end

    local item = progress[key] or {
      client = client and client.name or tostring(client_id),
    }

    item.title = value.title or item.title
    item.message = value.message or item.message
    item.percentage = value.percentage or item.percentage
    item.status = "running"

    progress[key] = item
    update(item)
  end,
})
