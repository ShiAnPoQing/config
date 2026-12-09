require("my")
vim.pack.add({ { src = "https://github.com/BrokenSunny/native-packer", version = "branch" } })
require("window").setup()
require("test").setup()
require("command")
require("global")
require("autocmds")
require("keymap").setup()
require("native-packer").add({
  require("plugins.local.neo-lsp"),
  require("plugins.download.style"),
  require("plugins.download.mini"),
  require("plugins.download.style.statuscol"),
  -- require("plugins.download.style.lualine"),
  require("plugins.download.misc.nvim-navic"),
  require("plugins.download.misc.repeat"),
  require("plugins.local.native-diagnostic"),
  require("plugins.local.reasonable-scroll"),
  require("plugins.local.reasonable-screen-move"),
  require("plugins.local.window-swap"),
  require("plugins.local.buffer-swap"),
  require("plugins.download.misc.linefuse"),
  require("plugins.local.move-line"),
  require("plugins.local.move-word"),
  require("plugins.local.cursorline"),
  require("plugins.local.file-details"),
  require("plugins.download.misc.lazydev"),
  -- require("plugins.download.misc.zen"),
  require("plugins.download.git.gitsigns"),
  require("plugins.download.snippet.luasnip"),
  require("plugins.download.cmp.blink-cmp"),
  require("plugins.download.fzf"),
  require("plugins.download.format.conform"),
  require("plugins.download.treesitter"),
  require("plugins.download.filemanager.oil"),
  require("plugins.download.filemanager.neo-tree"),
  -- require("plugins.download.misc.autopairs"),
  require("plugins.download.misc.nvim-ts-autotag"),
  -- require("plugins.download.misc.supermaven"),
  require("plugins.download.misc.grug-far"),
  require("plugins.download.misc.toggleterm"),
  require("plugins.download.tmux.vim-tmux-navigator"),
  -- require("plugins.download.misc.todo-comments"),
  require("plugins.download.window.winshift"),
  -- require("plugins.download.misc.flash"),
  require("plugins.download.misc.snacks"),
  -- require("plugins.download.misc.trouble"),
  require("plugins.download.tex"),
  require("plugins.download.markdown"),
  require("plugins.download.misc.neotest"),
  -- require("plugins.download.misc.noice"),
  require("plugins.download.misc.outline"),
  require("plugins.download.misc.nvim-web-devicons"),
  require("plugins.local.test.treesitter-textobject"),
  require("plugins.local.test.eye-track-treesitter"),
  require("plugins.local.test.eye"),
  require("plugins.local.doc"),
  -- require("plugins.local.surround"),
  -- require("plugins.download.misc.ts-comments"),
  -- require("plugins.download.misc.persistence"),
  -- require("plugins.download.misc.showkey"),
  require("plugins.download.misc.screenkey"),
  require("plugins.download.filemanager.yazi"),
  require("plugins.download.misc.misc"),
  -- require("plugins.download.ai.copilot"),
  require("plugins.local.test.bufferman"),
  -- require("plugins.download.ai.opencode"),
  require("plugins.local.test.lsp-layer"),
  -- require("plugins.test.pulseline"),
  -- require("plugins.local.shell-connect"),
  -- require("plugins.test.luma"),
  require("plugins.test.ring"),
  require("plugins.test.window-resize"),
  require("plugins.test._eye"),
  require("plugins.builtin"),
  require("plugins.test.command-proxy"),
  require("plugins.local.native-dir"),
  -- require("plugins.local.neo-tagstack"),
  -- require("plugins.local.visual-move"),
  -- require("plugins.local.bufferman"),
  -- require("plugins.local.test.statusline"),
  -- require("plugins.local.op-register"),
  -- require("plugins.local.simple-translate"),
  -- require("plugins.local.neo-winbar"),
  -- require("plugins.local.test.eye-track"),
})
--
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
require("option")
require("pro")
--
-- do
my.atom["repeat"].enable()
my.atom.marco.enable()
-- end
--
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
-- { "🌍", "🌎", "🌏" },
-- { "🕛", "🕐", "🕑", "🕒", "🕓", "🕔", "🕕", "🕖", "🕗", "🕘", "🕙", "🕚" },
-- { "⏳", "⌛", "⏳", "⌛" },
local spinner = {
  "▰▱▱▱▱▱▱",
  "▰▰▱▱▱▱▱",
  "▰▰▰▱▱▱▱",
  "▰▰▰▰▱▱▱",
  "▰▰▰▰▰▱▱",
  "▰▰▰▰▰▰▱",
  "▰▰▰▰▰▰▰",
}
-- local spinner = { "▁", "▂", "▃", "▄", "▅", "▆", "▇", "█", "▇", "▆", "▅", "▄", "▃", "▂" }
-- local spinner = { "[=   ]", "[==  ]", "[=== ]", "[ ===]", "[  ==]", "[   =]" }

local function get_key(client_id, token)
  return ("%d:%s"):format(client_id, tostring(token))
end

local index = 0
local function update(item)
  index = index % #spinner + 1
  local icon = spinner[index]
  local progress_message = {
    kind = "progress",
    title = item.title,
    percent = item.percentage,
    source = item.client,
    status = item.status,
  }

  if item.id then
    progress_message.id = item.id
  end

  item.id = api.nvim_echo({ { (item.message or item.title or "") .. " " .. icon } }, false, progress_message)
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
        index = #spinner - 1
        update(item)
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

local yank_keymaps = {
  ["<M-o>"] = {
    callback = function()
      my.edit.INSERT.yank_to_word_end(1, "+")
    end,
  },
  ["<M-i>"] = {
    callback = function()
      my.edit.INSERT.yank_to_word_start(-1, "+")
    end,
  },
  ["<M-Space>"] = {
    keymaps = {
      ["<M-i>"] = {
        callback = function()
          my.edit.INSERT.yank_to_word_end(-1, "+")
        end,
      },
      ["<M-o>"] = {
        callback = function()
          my.edit.INSERT.yank_to_word_start(1, "+")
        end,
      },
    },
  },
}

local function execute_keymap(keymaps)
  local key = my.key.from_term(vim.fn.keytrans(vim.fn.getcharstr(-1, { simplify = false })))
  local keymap = keymaps[key]
  if not keymap then
    vim.api.nvim_feedkeys(vim.keycode(key), "n", false)
    return
  end
  if keymap.callback then
    keymap.callback()
  end
  if keymap.keymaps and #vim.tbl_keys(keymap.keymaps) ~= 0 then
    execute_keymap(keymap.keymaps)
  end
end

my.keymap.set("i", "<M-y>", function()
  execute_keymap(yank_keymaps)
end)
