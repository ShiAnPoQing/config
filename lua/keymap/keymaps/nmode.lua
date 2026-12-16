--- @type table<string, my.keymap2.set._Spec>
return {
  ["<leader>k"] = {
    "K",
    "n",
  },
  -- Refresh lsp codelens
  ["<leader>cR"] = {
    function()
      vim.lsp.codelens.enable(true)
    end,
    "n",
    desc = "Refresh lsp codelens",
  },
  ["gd"] = {
    "<C-]>",
    "n",
  },
  ["<M-space><M-space><M-h>"] = {
    "<Home>i",
    "n",
  },
  ["<M-space><M-space><M-l>"] = {
    "<End>a",
    "n",
  },
  ["<space>h"] = {
    "<Cmd>lua my.win.cursor.motion.NORMAL.non_blank_line_start(0)<Cr>",
    "n",
    desc = "[motion]: non blank line start",
  },
  ["<space>l"] = {
    "<Cmd>lua my.win.cursor.motion.NORMAL.non_blank_line_end(0)<Cr>",
    "n",
    desc = "[motion]: non blank line end",
  },
  ["<space><space>h"] = {
    "<Cmd>lua my.win.cursor.motion.NORMAL.line_start(0)<Cr>",
    "n",
    desc = "[motion]: line start",
  },
  ["<space><space>l"] = {
    "<Cmd>lua my.win.cursor.motion.NORMAL.line_end(0)<Cr>",
    "n",
    desc = "[motion]: line end",
  },
  ["i"] = {
    "<Cmd>lua my.win.cursor.motion.NORMAL.word_start(-vim.v.count1, { wrap = false })<Cr>",
    "n",
    desc = "[motion]: backward word start",
  },
  ["o"] = {
    "<Cmd>lua my.win.cursor.motion.NORMAL.word_end(vim.v.count1, { wrap=false })<Cr>",
    "n",
    desc = "[motion]: forward word end",
  },
  ["I"] = {
    "<Cmd>lua my.win.cursor.motion.NORMAL.WORD_start(-vim.v.count1)<Cr>",
    "n",
    desc = "[motion]: backward WORD start",
  },
  ["O"] = {
    "<Cmd>lua my.win.cursor.motion.NORMAL.WORD_end(vim.v.count1)<Cr>",
    "n",
    desc = "[motion]: forward WORD end",
  },
  ["<space>i"] = {
    "<Cmd>lua my.win.cursor.motion.NORMAL.word_end(-vim.v.count1)<Cr>",
    "n",
    desc = "[motion]: backward word end",
  },
  ["<space>o"] = {
    "<Cmd>lua my.win.cursor.motion.NORMAL.word_start(vim.v.count1)<Cr>",
    "n",
    desc = "[motion]: forward word start",
  },
  ["<space>I"] = {
    "<Cmd>lua my.win.cursor.motion.NORMAL.WORD_end(-vim.v.count1)<Cr>",
    "n",
    desc = "[motion]: backward WORD end",
  },
  ["<space>O"] = {
    "<Cmd>lua my.win.cursor.motion.NORMAL.WORD_start(vim.v.count1)<Cr>",
    "n",
    desc = "[motion]: forward WORD start",
  },
  ["<S-space>I"] = {
    "<Cmd>lua my.win.cursor.motion.NORMAL.WORD_end(-vim.v.count1)<Cr>",
    "n",
    desc = "[motion]: backward WORD end",
  },
  ["<S-space>O"] = {
    "<Cmd>lua my.win.cursor.motion.NORMAL.WORD_start(vim.v.count1)<Cr>",
    "n",
    desc = "[motion]: forward WORD start",
  },

  ["<space>k"] = {
    {
      "<Cmd>lua my.win.cursor.motion.NORMAL.paragraph_start(-vim.v.count1)<Cr>",
      "n",
    },
    {
      "<cmd>lua my.motion.OPERATOR.backward_paragraph_start()<cr>",
      "o",
    },
    desc = "[motion]: backward paragraph start",
  },
  ["<space>j"] = {
    {
      "<Cmd>lua my.win.cursor.motion.NORMAL.paragraph_end(vim.v.count1)<Cr>",
      "n",
    },
    {
      "<cmd>lua my.motion.OPERATOR.forward_paragraph_end()<cr>",
      "o",
    },
    desc = "[motion]: forward paragraph end",
  },
  ["<space><space>k"] = {
    {
      "<Cmd>lua my.win.cursor.motion.NORMAL.paragraph_end(-vim.v.count1)<Cr>",
      "n",
    },
    {
      "<cmd>lua my.motion.OPERATOR.backward_paragraph_end()<cr>",
      "o",
    },
    desc = "[motion]: backward paragraph end",
  },
  ["<space><space>j"] = {
    {
      "<Cmd>lua my.win.cursor.motion.NORMAL.paragraph_start(vim.v.count1)<Cr>",
      "n",
    },
    {
      "<cmd>lua my.motion.OPERATOR.forward_paragraph_start()<cr>",
      "o",
    },
    desc = "[motion]: forward paragraph start",
  },

  ["<M-l>"] = {
    "la",
    "n",
    desc = "[motion][insert]: <right> insert",
  },
  ["<M-h>"] = {
    "hi",
    "n",
    desc = "[motion][insert]: <left> insert",
  },
  ["<M-S-l>"] = {
    "3la",
    "n",
    desc = "[motion][insert]: 3*<right> insert",
  },
  ["<M-S-h>"] = {
    "3hi",
    "n",
    desc = "[motion][insert]: 3*<left> insert",
  },

  --- Scroll
  ["<C-k>"] = {
    function()
      my.win.scroll.down(0, vim.v.count1)
    end,
    { "n", "x", "i" },
    desc = "[scroll]: [count] down",
  },
  ["<C-j>"] = {
    function()
      my.win.scroll.up(0, vim.v.count1)
    end,
    { "n", "x", "i" },
    desc = "[scroll]: [count] up",
  },
  ["<C-l>"] = {
    function()
      my.win.scroll.right(0, vim.v.count1 * 2)
    end,
    { "n", "x", "i" },
    desc = "[scroll]: [count] right",
  },
  ["<C-h>"] = {
    {
      function()
        my.win.scroll.left(0, vim.v.count1 * 2)
      end,
      { "n", "x" },
    },
    {
      "<Cmd>lua my.scroll.left()<Cr>",
      "i",
    },
    desc = "[scroll]: [count] left",
  },
  ["<C-u>"] = {
    function()
      my.win.scroll.half_page_up(0, vim.v.count1)
    end,
    { "n", "x" },
    desc = "[scroll]: [count] half page up",
  },
  ["<C-d>"] = {
    function()
      my.win.scroll.half_page_down(0, vim.v.count1)
    end,
    { "n", "x" },
    desc = "[scroll]: [count] half page down",
  },
  ["<C-S-k>"] = {
    {
      function()
        my.win.scroll.page_up(0, vim.v.count1)
      end,
      { "n", "x" },
    },
    {
      function()
        my.win.scroll.page_up(0, 1)
      end,
      "i",
    },
    desc = "[scroll]: [count] page up",
  },
  ["<C-S-j>"] = {
    {
      function()
        my.win.scroll.page_down(0, vim.v.count1)
      end,
      { "n", "x" },
    },
    {
      function()
        my.win.scroll.page_down(0, 1)
      end,
      "i",
    },
    desc = "[scroll]: [count] page down",
  },
  ["<C-S-l>"] = {
    function()
      my.win.scroll.page_right(0, vim.v.count1)
    end,
    "n",
    desc = "[scroll]: [count] page right",
  },
  ["<C-S-h>"] = {
    function()
      my.win.scroll.page_left(0, vim.v.count1)
    end,
    "n",
    desc = "[scroll]: [count] page left",
  },
  ["<space><C-j>"] = {
    function()
      my.wo.scroll_only = not my.wo.scroll_only
      my.win.scroll.up(0, vim.v.count1)
    end,
    { "n", "x" },
    desc = "[scorll]: [count] up(only scroll)",
  },
  ["<space><C-k>"] = {
    function()
      my.wo.scroll_only = not my.wo.scroll_only
      my.win.scroll.down(0, vim.v.count1)
    end,
    { "n", "x" },
    desc = "[scroll]: [count] down(only scroll)",
  },
  ["<space><C-l>"] = {
    function()
      my.wo.scroll_only = not my.wo.scroll_only
      my.win.scroll.right(0, vim.v.count1)
    end,
    { "n", "x" },
    desc = "[scroll]: [count] right(only scroll)",
  },
  ["<space><C-h>"] = {
    function()
      my.wo.scroll_only = not my.wo.scroll_only
      my.win.scroll.left(0, vim.v.count1)
    end,
    { "n", "x" },
    desc = "[scroll]: [count] left(only scroll)",
  },

  --- Comment
  ["<C-/>"] = {
    {
      function()
        return require("vim._comment").operator() .. "_"
      end,
      "n",
      expr = true,
      desc = "Toggle comment line",
    },
    {
      function()
        return require("vim._comment").operator()
      end,
      "x",
      expr = true,
      desc = "Toggle Comment",
    },
    {
      function()
        require("vim._comment").textobject()
      end,
      "o",
      desc = "Comment textobject",
    },
    {
      function()
        return "<Esc>" .. require("vim._comment").operator() .. "_a"
      end,
      "i",
      desc = "Toggle Comment",
      expr = true,
    },
  },
  ["<C-_>"] = {
    {
      function()
        return require("vim._comment").operator() .. "_"
      end,
      "n",
      expr = true,
      desc = "Toggle comment line",
    },
    {
      function()
        return require("vim._comment").operator()
      end,
      "x",
      expr = true,
      desc = "Toggle Comment",
    },
    {
      function()
        require("vim._comment").textobject()
      end,
      "o",
      desc = "Comment textobject",
    },
    {
      function()
        return "<Esc>" .. require("vim._comment").operator() .. "_a"
      end,
      "i",
      desc = "Toggle Comment",
      expr = true,
    },
  },

  --- Location list
  -- ["<leader>lo"] = { "<cmd>lopen<cr>zz", "n", desc = "Open location list" },
  ["<leader>lc"] = { "<cmd>lclose<cr>zz", "n", desc = "Close location list" },
  ["<leader>lo"] = {
    function()
      ---@diagnostic disable-next-line: param-type-mismatch
      pcall(vim.cmd, "lnewer" .. vim.v.count1)
    end,
    "n",
    desc = "Newer location list",
  },
  ["<leader>li"] = {
    function()
      ---@diagnostic disable-next-line: param-type-mismatch
      pcall(vim.cmd, "lolder" .. vim.v.count1)
    end,
    "n",
    desc = "Older location list",
  },
  ["<leader>ll"] = {
    function()
      require("builtin.location").toggle()
    end,
    "n",
    desc = "Toggle Location List",
  },
  ["]l"] = {
    function()
      local function callback()
        require("builtin.location").goto_next_location()
        require("repeat").set_motion(callback)
      end
      callback()
    end,
    "n",
    desc = "Next location list",
  },
  ["[l"] = {
    function()
      local function callback()
        require("builtin.location").goto_prev_location()
        require("repeat").set_motion(callback)
      end
      callback()
    end,
    "n",
    desc = "Previous location list",
  },
  -- "[L"
  -- "]L"
  ["[<C-l>"] = {
    function()
      local count = vim.v.count1
      --- @diagnostic disable-next-line
      local ok = pcall(vim.cmd, count .. "lpfile")
      if not ok then
        vim.cmd("llast")
      end
    end,
    "n",
    desc = "Display the last location in the [count] previous file in the list that includes a file name.",
  },
  ["]<C-l>"] = {
    function()
      local count = vim.v.count1
      --- @diagnostic disable-next-line
      local ok = pcall(vim.cmd, count .. "lnfile")
      if not ok then
        vim.cmd("lfirst")
      end
    end,
    "n",
    desc = "Display the first location in the [count] next file in the list that includes a file name.",
  },

  --- Operator
  ["y"] = {
    {
      function()
        return my.operator.yank()
      end,
      "n",
      expr = true,
      desc = "[operator]: yank",
    },
    {
      function()
        if my.operator.is_yank_operator() then
          return "_"
        end
        return "<esc>"
      end,
      "o",
      expr = true,
    },
  },
  ["d"] = {
    {
      function()
        return my.operator.delete()
      end,
      "n",
      expr = true,
      desc = "[operator]: delete",
    },
    {
      function()
        if my.operator.is_delete_operator() then
          return "_"
        end
      end,
      "o",
      expr = true,
    },
  },
  ["-"] = {
    {
      function()
        return my.operator.join()
      end,
      "n",
      expr = true,
      desc = "[operator]: join",
    },
    {
      function()
        if my.operator.is_join_operator() then
          return "_"
        end
      end,
      "o",
      expr = true,
    },
  },
  ["g-"] = {
    {
      function()
        return my.operator.join({ only_join = true })
      end,
      "n",
      expr = true,
      desc = "[operator]: join",
    },
    {
      function()
        if my.operator.is_join_operator() then
          return "_"
        end
      end,
      "o",
      expr = true,
    },
  },
  ["gU"] = {
    {
      function()
        return my.operator.uppercase()
      end,
      "n",
      expr = true,
      desc = "[operator]: uppercase",
    },
    {
      function()
        if my.operator.is_uppercase_operator() then
          return "_"
        end
      end,
      "o",
      expr = true,
    },
  },
  ["gu"] = {
    {
      function()
        return my.operator.lowercase()
      end,
      "n",
      expr = true,
      desc = "[operator]: lowercase",
    },
    {
      function()
        if my.operator.is_lowercase_operator() then
          return "_"
        end
        return "<esc>"
      end,
      "o",
      expr = true,
    },
  },

  --- Jump
  ["`'"] = {
    function()
      my.motion.jump.jump_prev(-1)
    end,
    "n",
    desc = "Go to last position of jumplist",
  },
  ["<C-i>"] = {
    function()
      my.motion.jump(-vim.v.count1, { scope = "global" })
    end,
    { "n", "x" },
    desc = "Go to [count] older cursor position",
  },
  ["<C-o>"] = {
    function()
      my.motion.jump(vim.v.count1, { scope = "global" })
    end,
    { "n", "x" },
    desc = "Go to [count] newer cursor position",
  },
  ["<C-S-i>"] = {
    function()
      my.motion.jump.buffer(-vim.v.count1)
    end,
    "n",
    desc = "Go to [count] older buffer[last cursor position]",
  },
  ["<C-S-o>"] = {
    function()
      my.motion.jump.buffer(vim.v.count1)
    end,
    "n",
    desc = "Go to [count] newer buffer[first cursor position]",
  },
  ["<C-M-i>"] = {
    function()
      my.motion.jump(-vim.v.count1, { scope = "local" })
    end,
    "n",
    desc = "Go to [count] older cursor position[current buffer]",
  },
  ["<C-M-o>"] = {
    function()
      my.motion.jump(vim.v.count1, { scope = "local" })
    end,
    "n",
    desc = "Go to [count] newer cursor position[current buffer]",
  },

  -- Fold
  ["<CR>"] = {
    function()
      if vim.fn.foldlevel(vim.fn.line(".")) > 0 then
        return "zo"
      end
    end,
    "n",
    expr = true,
    exclude_ft = { "prompt", "qf", "neo-tree", "netrw", "oil" },
  },
  -- ["<S-CR>"] = {
  --   "zMzv",
  --   "n",
  --   desc = "Focus current Fold",
  -- },
  ["<C-c>"] = {
    function()
      local region = vim.fn.getregionpos(vim.fn.getpos("v"), vim.fn.getpos("."))[1]
      local text = vim.api.nvim_buf_get_text(0, region[1][2] - 1, region[1][3] - 1, region[2][2] - 1, region[2][3], {})
      vim.fn.setreg('"', vim.fn.join(text, ""))
    end,
    "s",
    desc = "yank select",
  },

  -- Window
  ["<C-w><C-w>v"] = {
    function()
      local splitright = vim.o.splitright
      if splitright then
        vim.cmd("leftabove vsplit")
      else
        vim.cmd("rightbelow vsplit")
      end
    end,
    "n",
  },
  ["<C-w><C-w>s"] = {
    function()
      local splitbelow = vim.o.splitbelow
      if splitbelow then
        vim.cmd("leftabove split")
      else
        vim.cmd("rightbelow split")
      end
    end,
    "n",
  },
  ["<C-w><C-w><C-v>"] = {
    function()
      local splitright = vim.o.splitright
      if splitright then
        vim.cmd("leftabove vsplit")
      else
        vim.cmd("rightbelow vsplit")
      end
    end,
    "n",
  },
  ["<C-w><C-w><C-s>"] = {
    function()
      local splitbelow = vim.o.splitbelow
      if splitbelow then
        vim.cmd("leftabove split")
      else
        vim.cmd("rightbelow split")
      end
    end,
    "n",
  },

  --- QuickFix
  -- Open QuickFix List
  -- ["<leader>qo"] = {
  --   "<cmd>copen<cr>zz",
  --   "n",
  --   desc = "Open QuickFix List",
  -- },
  ["<leader>qo"] = {
    function()
      ---@diagnostic disable-next-line: param-type-mismatch
      pcall(vim.cmd, "cnewer" .. vim.v.count1)
    end,
    "n",
    desc = "Newer QuickFix List",
  },
  ["<leader>qi"] = {
    function()
      ---@diagnostic disable-next-line: param-type-mismatch
      pcall(vim.cmd, "colder" .. vim.v.count1)
    end,
    "n",
    desc = "Older QuickFix List",
  },
  ["<leader>qc"] = {
    "<cmd>cclose<cr>zz",
    "n",
    desc = "Close QuickFix List",
  },
  ["<leader>qq"] = {
    function()
      local function callback()
        require("builtin.quickfix").toggle()
        require("repeat").set_motion(callback)
      end
      callback()
    end,
    "n",
    desc = "Toggle QuickFix List",
  },
  ["[q"] = {
    function()
      local function callback()
        require("builtin.quickfix").goto_prev_error()
        require("repeat").set_motion(callback)
      end
      callback()
    end,
    "n",
    desc = "Display the [count] previous error in the list that includes a file name.",
  },
  ["]q"] = {
    function()
      local function callback()
        require("builtin.quickfix").goto_next_error()
        require("repeat").set_motion(callback)
      end
      callback()
    end,
    "n",
    desc = "Display the [count] next error in the list that includes a file name.",
  },
  -- "[Q"
  -- "]Q"
  ["[<C-q>"] = {
    function()
      local count = vim.v.count1
      --- @diagnostic disable-next-line
      local ok = pcall(vim.cmd, count .. "cpfile")
      if not ok then
        vim.cmd("clast")
      end
    end,
    "n",
    desc = "Display the last error in the [count] previous file in the list that includes a file name.",
  },
  ["]<C-q>"] = {
    function()
      local count = vim.v.count1
      --- @diagnostic disable-next-line
      local ok = pcall(vim.cmd, count .. "cnfile")
      if not ok then
        vim.cmd("cfirst")
      end
    end,
    "n",
    desc = "Display the first error in the [count] next file in the list that includes a file name.",
  },

  --- Switch Option
  -- ["<leader>wb"] = {
  --   function()
  --     local winbar = vim.opt.winbar:get()
  --   end,
  --   "n",
  -- },
  ["<leader>bg"] = {
    function()
      local bg = vim.o.background
      if bg == "dark" then
        vim.o.background = "light"
      else
        vim.o.background = "dark"
      end
    end,
    "n",
  },
  ["<leader>so"] = {
    function()
      --'scrolloff': global or local to window
      local scrolloff = vim.wo.scrolloff
      if scrolloff ~= 999 then
        vim.wo.scrolloff = 999
      else
        vim.wo.scrolloff = 0
      end
    end,
    "n",
    desc = "Switch the cursor line will always be in the middle of the window or not",
  },
  ["<leader>vso"] = {
    function()
      --'sidescrolloff': global or local to window
      local sidescrolloff = vim.wo.sidescrolloff
      if sidescrolloff ~= 999 then
        vim.wo.sidescrolloff = 999
      else
        vim.wo.sidescrolloff = 999
      end
    end,
    "n",
    desc = "Switch the cursor line will always be in the middle of the window or not",
  },
  ["<leader>st"] = {
    function()
      ---@diagnostic disable-next-line: param-type-mismatch
      local laststatus = vim.opt.laststatus:get()
      if laststatus == 0 then
        vim.opt.laststatus = 3
      else
        vim.opt.laststatus = 0
      end
    end,
    "n",
    desc = "Switch laststatus",
  },
  ["<leader>vt"] = {
    function()
      -- 'virtualedit': global or local to window
      ---@diagnostic disable-next-line: param-type-mismatch
      local value = vim.opt.virtualedit:get()[1]
      if value == "all" then
        vim.opt.virtualedit = "none"
      else
        vim.opt.virtualedit = "all"
      end
    end,
    "n",
    desc = "Switch virtualedit",
  },
  ["<space><space>-"] = {
    function()
      -- 'wrap': local to window
      local wrap = vim.wo[0][0].wrap
      if wrap then
        vim.wo[0][0].wrap = false
      else
        vim.wo[0][0].wrap = true
      end
    end,
    "n",
    desc = "Switch wrap",
  },
  ["<leader>sh"] = {
    function()
      -- 'signcolumn': local to window
      local value = vim.wo[0][0].signcolumn
      if string.sub(value, 1, 1) == "y" then
        vim.wo[0][0].signcolumn = "no"
      else
        vim.wo[0][0].signcolumn = "yes:1"
      end
    end,
    "n",
    desc = "Switch signcolumn",
  },
  ["<leader>nb"] = {
    function()
      -- 'number': local to window
      local value = vim.wo[0][0].number
      if value then
        vim.wo[0][0].number = false
      else
        vim.wo[0][0].number = true
      end
    end,
    "n",
    desc = "Switch number",
  },
  ["<leader>Nb"] = {
    function()
      -- 'relativenumber': local to window
      local value = vim.wo[0][0].relativenumber
      if value then
        vim.wo[0][0].relativenumber = false
      else
        vim.wo[0][0].relativenumber = true
      end
    end,
    "n",
    desc = "Switch relativenumber",
  },
  ["<leader>NB"] = {
    function()
      ---@diagnostic disable-next-line: undefined-field
      if vim.opt["relativenumber"]:get() or vim.opt.number:get() then
        vim.opt.relativenumber = false
        vim.opt.number = false
        return
      end

      if not vim.opt["relativenumber"]:get() and not vim.opt.number:get() then
        vim.opt.relativenumber = true
        vim.opt.number = true
      end
    end,
    "n",
    desc = "Switch number column",
  },
  ["<leader>cll"] = {
    function()
      -- 'colorcolumn': local to window
      if vim.wo[0][0].colorcolumn == "" then
        vim.wo[0][0].colorcolumn = "72"
      else
        vim.wo[0][0].colorcolumn = ""
      end
    end,
    "n",
    desc = "Switch colorcolumn",
  },
  ["<leader>ig"] = {
    function()
      -- 'ignorecase': global
      vim.o.ignorecase = not vim.o.ignorecase
    end,
    "n",
    desc = "Switch ignorecase",
  },
  -- ["<leader>li"] = {
  --   function()
  --     -- 'list': local to window
  --     vim.wo[0][0].list = not vim.wo[0][0].list
  --   end,
  --   "n",
  --   desc = "Switch list",
  -- },
  ["<leader>hl"] = {
    function()
      -- 'hlsearch': global
      vim.o.hlsearch = not vim.o.hlsearch
    end,
    "n",
    desc = "Switch hlsearch",
  },

  ["<BS>"] = {
    { "s", "n", desc = "same as 's'" },
    { "d", "x", desc = "same as 'd'" },
  },
  ["<S-BS>"] = {
    { "x", "n" },
    desc = "Delete character after the cursor",
  },
  ["<C-bs>"] = {
    { '"_ciw', "n" },
    desc = "Delete cword(before)",
  },
  ["<M-BS>"] = {
    { '"_ciw', "n" },
    desc = "Delete the cword(after)",
  },
  ["<C-S-BS>"] = {
    { '"_ciW', "n" },
    desc = "Delete the CWORD(before)",
  },
  ["<M-S-BS>"] = {
    { '"_ciW', "n" },
    desc = "Delete the CWORD(after)",
  },

  ["<leader>cd"] = {
    "<cmd>Cd<CR>",
    "n",
    desc = "Change directory to file(Global)",
  },
  ["<leader>tcd"] = {
    "<cmd>Tcd<CR>",
    "n",
    desc = "Change directory to file(Current Tabpage)",
  },
  ["<leader>lcd"] = {
    "<cmd>Lcd<CR>",
    "n",
    desc = "Change directory to file(Current Window)",
  },
  ["<leader>bcd"] = {
    "<cmd>Bcd<CR>",
    "n",
    desc = "Change directory to file(Current Buffer)",
  },
}
