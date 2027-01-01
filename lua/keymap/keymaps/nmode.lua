--- @type table<string, my.keymaps.set._Spec>
return {
  ["w"] = { "i", "n" },
  ["e"] = { "a", "n" },
  ["W"] = {
    "<Cmd>lua my.insert.NORMAL.line_start(0)<cr>",
    "n",
    desc = "[insert]: line start [count] insert",
  },
  ["E"] = {
    "<Cmd>lua my.insert.NORMAL.line_end(0)<cr>",
    "n",
    desc = "[insert]: line end [count] insert",
  },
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
  ["<M-i>"] = {
    "bi",
    "n",
    desc = "Backward to the start of word[count] and start insert mode",
  },
  ["<M-o>"] = {
    "ea",
    "n",
    desc = "Forword to the end of the word[count] and start insert mode",
  },
  ["<M-S-i>"] = {
    "Bi",
    "n",
    desc = "Backward to the start of WORD and start insert mode",
  },
  ["<M-S-o>"] = {
    "Ea",
    "n",
    desc = "Forword to the end of the WORD and start insert mode",
  },
  ["<space>h"] = {
    "<Cmd>lua my.win.cursor.motion.non_blank_line_start(0, 0)<Cr>",
    "n",
    desc = "[motion]: non blank line start",
  },
  ["<space>w"] = {
    "<Cmd>lua my.insert.NORMAL.non_blank_line_start(0)<Cr>",
    "n",
    desc = "[insert]: non blank line start [count] insert",
  },
  ["<M-space><M-h>"] = {
    "<Cmd>lua my.insert.NORMAL.non_blank_line_start(0)<Cr>",
    "n",
    desc = "[insert]: non blank line start [count] insert",
  },
  ["<space>l"] = {
    "<Cmd>lua my.win.cursor.motion.non_blank_line_end(0, 0)<Cr>",
    "n",
    desc = "[motion]: non blank line end",
  },
  ["<space>e"] = {
    "<Cmd>lua my.insert.NORMAL.non_blank_line_end(0)<Cr>",
    "n",
    desc = "[insert]: non blank line end [count] insert",
  },
  ["<M-space><M-l>"] = {
    "<Cmd>lua my.insert.NORMAL.non_blank_line_end(0)<Cr>",
    "n",
    desc = "[insert]: non blank line end [count] insert",
  },
  ["<space><space>h"] = {
    "<Cmd>lua my.win.cursor.motion.line_start(0, 0)<Cr>",
    "n",
    desc = "[motion]: line start",
  },
  ["<space><space>w"] = {
    "<Cmd>lua my.insert.NORMAL.line_start(0)<cr>",
    "n",
    desc = "[insert]: line start [count] insert",
  },
  ["<space><space>l"] = {
    "<Cmd>lua my.win.cursor.motion.line_end(0, 0)<Cr>",
    "n",
    desc = "[motion]: line end",
  },
  ["<space><space>e"] = {
    "<Cmd>lua my.insert.NORMAL.line_end(0)<cr>",
    "n",
    desc = "[insert]: line end [count] insert",
  },
  ["i"] = {
    "<Cmd>lua my.win.cursor.motion.word_start(0, -vim.v.count1)<Cr>",
    "n",
    desc = "[motion]: backward word start",
  },
  ["o"] = {
    "<Cmd>lua my.win.cursor.motion.word_end(0, vim.v.count1)<Cr>",
    "n",
    desc = "[motion]: forward word end",
  },
  ["I"] = {
    "<Cmd>lua my.win.cursor.motion.WORD_start(0, -vim.v.count1)<Cr>",
    "n",
    desc = "[motion]: backward WORD start",
  },
  ["O"] = {
    "<Cmd>lua my.win.cursor.motion.WORD_end(0, vim.v.count1)<Cr>",
    "n",
    desc = "[motion]: forward WORD end",
  },
  ["<space>i"] = {
    "<Cmd>lua my.win.cursor.motion.word_end(0, -vim.v.count1)<Cr>",
    "n",
    desc = "[motion]: backward word end",
  },
  ["<space>o"] = {
    "<Cmd>lua my.win.cursor.motion.word_start(0, vim.v.count1)<Cr>",
    "n",
    desc = "[motion]: forward word start",
  },
  ["<space>I"] = {
    "<Cmd>lua my.win.cursor.motion.WORD_end(0, -vim.v.count1)<Cr>",
    "n",
    desc = "[motion]: backward WORD end",
  },
  ["<space>O"] = {
    "<Cmd>lua my.win.cursor.motion.WORD_start(0, vim.v.count1)<Cr>",
    "n",
    desc = "[motion]: forward WORD start",
  },
  ["<S-space>I"] = {
    "<Cmd>lua my.win.cursor.motion.WORD_end(0, -vim.v.count1)<Cr>",
    "n",
    desc = "[motion]: backward WORD end",
  },
  ["<S-space>O"] = {
    "<Cmd>lua my.win.cursor.motion.WORD_start(0, vim.v.count1)<Cr>",
    "n",
    desc = "[motion]: forward WORD start",
  },

  ["<space>k"] = {
    {
      "<Cmd>lua my.win.cursor.motion.paragraph_start(0, -vim.v.count1)<Cr>",
      "n",
    },
    {
      "<cmd>lua my.motion.OPERATOR.backward_paragraph_start(0)<cr>",
      "o",
    },
    desc = "[motion]: backward paragraph start",
  },
  ["<space>j"] = {
    {
      "<Cmd>lua my.win.cursor.motion.paragraph_end(0, vim.v.count1)<Cr>",
      "n",
    },
    {
      "<cmd>lua my.motion.OPERATOR.forward_paragraph_end(0)<cr>",
      "o",
    },
    desc = "[motion]: forward paragraph end",
  },
  ["<space><space>k"] = {
    {
      "<Cmd>lua my.win.cursor.motion.paragraph_end(0, -vim.v.count1)<Cr>",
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
      "<Cmd>lua my.win.cursor.motion.paragraph_start(0, vim.v.count1)<Cr>",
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
  ["<ScrollWheelDown>"] = {
    function()
      my.o.scroll_only = true
      my.win.scroll.down(0, vim.v.count1)
      my.o.scroll_only = false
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
  ["<ScrollWheelUp>"] = {
    function()
      my.o.scroll_only = true
      my.win.scroll.up(0, vim.v.count1)
      my.o.scroll_only = false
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
  ["<S-ScrollWheelUp>"] = {
    function()
      my.o.scroll_only = true
      my.win.scroll.right(0, vim.v.count1 * 2)
      my.o.scroll_only = false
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
  ["<S-ScrollWheelDown>"] = {
    {
      function()
        my.o.scroll_only = true
        my.win.scroll.left(0, vim.v.count1 * 2)
        my.o.scroll_only = false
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
  ["<C-ScrollWheelUp>"] = {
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
  ["<C-ScrollWheelDown>"] = {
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
  -- ["y"] = {
  --   {
  --     function()
  --       return my.operator.yank()
  --     end,
  --     "n",
  --     expr = true,
  --     desc = "[operator]: yank",
  --   },
  --   {
  --     function()
  --       if my.operator.is_yank_operator() then
  --         return "_"
  --       end
  --       return "<esc>"
  --     end,
  --     "o",
  --     expr = true,
  --   },
  -- },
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
    exclude_ft = { "prompt", "qf", "neo-tree", "netrw", "oil", "directory" },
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
  --- CmdWin
  ["q:"] = {
    function()
      my.cmdwin.toggle(":")
    end,
    { "n", "x" },
    exclude_ft = { "pager", "qf", "buflist" },
    desc = "Toggle cmdwin[:]",
  },
  ["q/"] = {
    function()
      my.cmdwin.toggle("/")
    end,
    { "n", "x" },
    exclude_ft = { "pager", "qf", "buflist" },
    desc = "Toggle cmdwin[/]",
  },
  ["q?"] = {
    function()
      my.cmdwin.toggle("?")
    end,
    { "n", "x" },
    exclude_ft = { "pager", "qf", "buflist" },
    desc = "Toggle cmdwin[?]",
  },

  --- Start Insert Mode
  ["<space><M-i>"] = {
    { "gea", "n", desc = "Start insert mode at previous word end" },
  },
  -- normal mode into insert mode Ea
  ["<space><M-S-i>"] = {
    { "gEa", "n", desc = "Start insert mode at previous WORD end" },
  },
  -- normal mode into insert mode: wi
  ["<space><M-o>"] = {
    { "wi", "n", desc = "Start insert mode at next word start" },
  },
  -- normal mode into insert mode: Wi
  ["<space><M-S-o>"] = {
    { "Wi", "n", desc = "Start insert mode at next WORD start" },
  },
  ["aw"] = {
    function()
      local count = vim.v.count1
      -- <Esc> used to clear count
      return "<esc>g^" .. count .. "i"
    end,
    "n",
    expr = true,
    desc = "insert: screen first non-blank character",
  },
  ["ae"] = {
    function()
      local count = vim.v.count1
      -- <Esc> used to clear count
      return "<esc>g<end>" .. count .. "a"
    end,
    "n",
    expr = true,
    desc = "insert: screen last non-blank character",
  },
  ["aaw"] = {
    function()
      local count = vim.v.count1
      -- <Esc> used to clear count(虽然 g0 不支持计数)
      return "<esc>g0" .. count .. "i"
    end,
    "n",
    expr = true,
    desc = "insert: screen first character",
  },
  ["aae"] = {
    function()
      local count = vim.v.count1
      -- <Esc> used to clear count
      return "<esc>g$" .. count .. "a"
    end,
    "n",
    expr = true,
    desc = "insert: screen last character",
  },
  ["aW"] = {
    function()
      local count = vim.v.count1
      -- <Esc> used to clear count(虽然 g0 不支持计数)
      return "<esc>g0" .. count .. "i"
    end,
    "n",
    expr = true,
    desc = "insert: screen first character",
  },
  ["aE"] = {
    function()
      local count = vim.v.count1
      -- <Esc> used to clear count
      return "<esc>g$" .. count .. "a"
    end,
    "n",
    expr = true,
    desc = "insert: screen last character",
  },
  ["gw"] = {
    "gi",
    "n",
    desc = "Insert text in the same position as where Insert mode was stopped last time in the current buffer.",
  },
  ["ge"] = {
    "gi",
    "n",
    desc = "Insert text in the same position as where Insert mode was stopped last time in the current buffer.",
  },

  --- Multicursor
  ["<S-space>h"] = {
    function()
      vim.cmd("normal! 1q=")
      vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<space>h", true, false, true), "mt", false)
      vim.api.nvim_create_autocmd("CmdAtom", {
        callback = function()
          vim.cmd("normal! 2q=")
          return true
        end,
      })
    end,
    "n",
  },
  ["<S-space>l"] = {
    function()
      vim.cmd("normal! 1q=")
      vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<space>l", true, false, true), "mt", false)
      vim.api.nvim_create_autocmd("CmdAtom", {
        callback = function()
          vim.cmd("normal! 2q=")
          return true
        end,
      })
    end,
    "n",
  },
  ["<S-space><S-space>h"] = {
    function()
      vim.cmd("normal! 1q=")
      vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<space><space>h", true, false, true), "mt", false)
      vim.api.nvim_create_autocmd("CmdAtom", {
        callback = function()
          vim.cmd("normal! 2q=")
          return true
        end,
      })
    end,
    "n",
  },
  ["<S-space><S-space>l"] = {
    function()
      vim.cmd("normal! 1q=")
      vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<space><space>l", true, false, true), "mt", false)
      vim.api.nvim_create_autocmd("CmdAtom", {
        callback = function()
          vim.cmd("normal! 2q=")
          return true
        end,
      })
    end,
    "n",
  },
  ["[c"] = {
    function()
      my.win.cursor.switch(0, -vim.v.count1)
    end,
    "n",
    desc = "[curosr]: switch to [count] previous curosr",
  },
  ["]c"] = {
    function()
      my.win.cursor.switch(0, vim.v.count1)
    end,
    "n",
    desc = "[cursor]: switch to [count] next cursor",
  },
  --- multi-cursor yank
  --- 1. 目前指针对于 unamed register 有效，同时考虑 */+ 寄存器继承问题
  ---    因为 "ay 总是需要显式 yank，所以有待考量
  --- 2. 非显式 yank 时，默认合并
  --- 3. 显式 yank 时，不合并
  -- ["y"] = {
  --   function()
  --     --- For clipboard = unamedplus
  --     --- yy ==
  --     -- vim.print(vim.v.register)
  --     if #vim.api.nvim_buf_get_extmarks(0, mc, 0, -1, { limit = 1 }) > 0 then
  --       yanking = true
  --       multicursor_yanks = {}
  --       vim.api.nvim_create_autocmd("CmdAtom", {
  --         callback = function(ev)
  --           local data = ev.data --[[@as vim.event.cmdatom.data]]
  --           --- Perform an explicit yank during multi-cursor editing; do not concatenate or merge.
  --           --- 保留原始行为
  --           -- if data.operator == "y" and data.reg and data.reg ~= "" then
  --           -- else
  --           --   vim.fn.setreg(data.reg)
  --           -- end
  --           -- vim.print(multicursor_yanks)
  --           yanking = nil
  --           multicursor_yanks = nil
  --           return true
  --         end,
  --       })
  --     end
  --     return "y"
  --   end,
  --   "n",
  --   expr = true,
  -- },
  ["<leader>/"] = {
    function()
      my.multicursor.add_by_search()
    end,
    { "n", "x" },
  },
  ["<C-LeftMouse>"] = {
    function()
      my.multicursor.mouse.click()
    end,
    { "n", "i" },
  },
  ["<C-LeftDrag>"] = {
    function()
      my.multicursor.mouse.drag()
    end,
    { "n", "i" },
  },
  ["<C-LeftRelease>"] = {
    function()
      my.multicursor.mouse.release()
    end,
    { "n", "i" },
  },
  ["q-"] = {
    function()
      vim.cmd("normal! 1q=")
      vim.api.nvim_create_autocmd("CmdAtom", {
        callback = function(ev)
          if ev.data.lhs == "q-" then
            return -- Skip the mapping itself.
          end
          vim.cmd("normal! 2q=")
          return true -- Delete the handler.
        end,
      })
    end,
    "n",
    exclude_ft = { "cmd", "msg", "pager", "dialog", "qf", "buflist" },
    desc = "q-{motion}: multicursor: follow {motion} once",
  },

  --- File
  ["m%"] = {
    function()
      local buf = vim.api.nvim_get_current_buf()
      local bufname = vim.api.nvim_buf_get_name(buf)
      if bufname == "" then
        vim.api.nvim_feedkeys(":e ", "n", false)
        return
      end
      local dir = vim.fs.dirname(bufname)
      if not vim.fn.isdirectory(dir) then
        return
      end
      vim.api.nvim_feedkeys(":e " .. dir .. "/", "n", false)
    end,
    "n",
    desc = ":e directory[current buffer]",
  },
  ["<leader>ms"] = {
    function()
      vim.system({ "tree" }, { text = true }, function(out)
        vim.print(out.stdout)
      end)
    end,
    "n",
    desc = "Show Current Directory Tree",
  },
  ["<leader>md"] = {
    function()
      local win = vim.api.nvim_get_current_win()
      local cwd = vim.fn.getcwd(win)
      vim.ui.input({
        prompt = "Create New Directory: " .. cwd .. "/",
        completion = "dir_in_path",
      }, function(input)
        if input then
          local name = cwd .. "/" .. input
          vim.fn.mkdir(name, "p")
          vim.notify("Success Created New Directory: " .. name)
        end
      end)
    end,
    "n",
    desc = "Create New Directory",
  },
  ["<leader>mf"] = {
    function()
      local win = vim.api.nvim_get_current_win()
      local cwd = vim.fn.getcwd(win)
      vim.ui.input({
        prompt = "Create New File: " .. cwd .. "/",
        completion = "dir_in_path",
      }, function(input)
        if not input then
          return
        end

        local name = cwd .. "/" .. input
        vim.fn.writefile({}, name)
        vim.notify("Success Created New File: " .. name)
      end)
    end,
    "n",
    desc = "Create New File",
  },
  ["<leader>mF"] = {
    function()
      local win = vim.api.nvim_get_current_win()
      local cwd = vim.fn.getcwd(win)
      vim.ui.input({
        prompt = "Delete File: " .. cwd .. "/",
        completion = "file_in_path",
      }, function(input)
        if not input then
          return
        end
        vim.fn.delete(cwd .. "/" .. input)
        vim.notify("Success Deleted File: " .. cwd .. "/" .. input)
      end)
    end,
    "n",
    desc = "Delete File",
  },
  ["<leader>mD"] = {
    function()
      local win = vim.api.nvim_get_current_win()
      local cwd = vim.fn.getcwd(win)
      vim.ui.input({
        prompt = "Delete Directory: " .. cwd .. "/",
        completion = "dir_in_path",
      }, function(input)
        if not input then
          return
        end
        vim.fn.delete(cwd .. "/" .. input, "d")
        vim.notify("Success Deleted Directory: " .. cwd .. "/" .. input)
      end)
    end,
    "n",
    desc = "Delete Directory",
  },
  ["<leader>mr"] = {
    function()
      local path = vim.fn.expand("%:p")
      vim.ui.input({
        prompt = "Rename Current File " .. path .. " → ",
      }, function(input)
        if not input then
          return
        end
        local dir = vim.fn.fnamemodify(path, ":h")
        local new_name = dir .. "/" .. input
        local ok = pcall(vim.fn.rename, path, new_name)
        if ok then
          vim.cmd("e " .. new_name)
        end
      end)
    end,
    "n",
    desc = "Rename Current File",
  },
  ["<leader>yfn"] = {
    '<cmd>let @+ = expand("%")<CR>',
    "n",
    desc = "Copy file name",
  },
  ["<leader>yfp"] = {
    '<cmd>let @+ = expand("%:p")<CR>',
    "n",
    desc = "Copy file path",
  },

  --- Tagstack
  ["<C-]>"] = {
    function()
      -- Shut up!!!!!
      vim.cmd("silent! normal! " .. vim.keycode("<C-]>"))
    end,
    "n",
  },
  ["[t"] = {
    function()
      ---@diagnostic disable-next-line: param-type-mismatch
      local ok = pcall(vim.cmd, vim.v.count1 .. "tprevious")
      if vim.v.count1 == 1 then
        if not ok then
          ---@diagnostic disable-next-line: param-type-mismatch
          pcall(vim.cmd, "tlast")
        end
      else
        if not ok then
          ---@diagnostic disable-next-line: param-type-mismatch
          pcall(vim.cmd, "trewind")
        end
      end
    end,
    "n",
    desc = ":tprevious",
  },
  ["]t"] = {
    function()
      ---@diagnostic disable-next-line: param-type-mismatch
      local ok = pcall(vim.cmd, vim.v.count1 .. "tnext")
      if vim.v.count1 == 1 then
        if not ok then
          ---@diagnostic disable-next-line: param-type-mismatch
          pcall(vim.cmd, "trewind")
        end
      else
        if not ok then
          ---@diagnostic disable-next-line: param-type-mismatch
          pcall(vim.cmd, "tlast")
        end
      end
    end,
    "n",
    desc = ":tnext",
  },
  -- 如果当前不在 tagstack 栈顶或栈底
  -- :0tag<cr> 和 :0pop<cr> 跳转到当前 tag 位置
  ["{t"] = {
    {
      function()
        return "<cmd>" .. vim.v.count1 .. "pop | tags<cr>"
      end,
      "n",
      expr = true,
      desc = "Jump to [count] older entry in the tag stack (default 1)",
    },
  },
  ["}t"] = {
    {
      function()
        return "<cmd>" .. vim.v.count1 .. "tag | tags<cr>"
      end,
      "n",
      expr = true,
      desc = "Jump to [count] older entry in tag stack (default 1)",
    },
    { "<nop>", "x" },
  },
  -- ["<space>]"] = {
  --   function()
  --     -- return "<C-]>"
  --     -- local cwin = vim.api.nvim_get_current_win()
  --     -- local tagstack = vim.fn.gettagstack(cwin)
  --     -- local has
  --     -- for _, value in ipairs(tagstack.items) do
  --     --   if value.tagname == vim.fn.expand("<cword>") then
  --     --     has = true
  --     --     break
  --     --   end
  --     -- end
  --     -- if not has then
  --     --   return "<C-]>"
  --     -- end
  --
  --     local name = vim.fn.expand("<cword>") -- 默认使用光标下单词
  --
  --     -- 获取所有匹配 tag
  --     local tags = vim.fn.taglist(name)
  --     if #tags == 0 then
  --       print("No tags found for: " .. name)
  --       return
  --     end
  --
  --     -- 转成 location list entry
  --     local loclist = {}
  --     for _, t in ipairs(tags) do
  --       table.insert(loclist, {
  --         filename = t.filename,
  --         lnum = t.cmd:gsub(".*\\v(%d+).*", "%1"), -- 从 cmd 提取行号
  --         col = 1,
  --         text = t.name,
  --       })
  --     end
  --
  --     -- 把 location list 写入当前窗口
  --     vim.fn.setloclist(0, {}, " ", { title = "Tag matches: " .. name, items = loclist })
  --
  --     -- 打开 location list
  --     vim.cmd("lopen")
  --   end,
  --   { "n", "x" },
  --   -- expr = true,
  --   desc = "Jump to the definition of the keyword under the cursor",
  -- },

  --- Window
  --- Nvim buitin: <C-w><C-w> Same as <C-w>w, see |CTRL-W_w|
  --- My choice: <C-w><C-w> used to a new leader key
  --- NOTE: breaking change
  ["<C-w><C-w>"] = { "<nop>", { "n", "x" } },

  -- ["<C-w>="] = {
  --   function()
  --     require("builtin.maximize-window").equal_size()
  --   end,
  --   { "n", "x" },
  --   desc = 'Same as "CTRL-W =", but allows restoring the layout before "CTRL-W ="',
  -- },
  -- ["<C-w>|"] = {
  --   function()
  --     require("builtin.maximize-window").max_width()
  --   end,
  --   { "n", "x" },
  --   desc = 'Same as "CTRL-W |", but allows restoring the layout before "CTRL-W |"',
  -- },
  -- ["<C-w>_"] = {
  --   function()
  --     require("builtin.maximize-window").max_height()
  --   end,
  --   { "n", "x" },
  --   desc = 'Same as "CTRL-W _", but allows restoring the layout before "CTRL-W _"',
  -- },
  -- ["<C-w>m"] = {
  --   function()
  --     require("builtin.maximize-window").max_size()
  --   end,
  --   { "n", "x" },
  --   desc = 'Same as "CTRL-W | CTRL-W _", but allows restoring the layout before "CTRL-W | CTRL-W _"',
  -- },
  -- ["<C-w><C-m>"] = {
  --   function()
  --     require("builtin.maximize-window").max_size()
  --   end,
  --   { "n", "x" },
  --   desc = 'Same as "CTRL-W | CTRL-W _", but allows restoring the layout before "CTRL-W | CTRL-W _"',
  -- },
  -- ["<M-v>"] = {
  --   "<cmd>vsplit<cr>",
  --   "n",
  -- },
  -- ["<M-S-V>"] = {
  --   "<cmd>split<cr>",
  --   "n",
  -- },
  -- ["<M-=>"] = { "<C-w>=", "n" },
  -- ["<M-n>"] = { "<C-w>n", "n" },
  -- ["<space><C-M-n>"] = {
  --   function()
  --     vim.api.nvim_exec2(
  --       [[
  --   vsplit
  --   e n
  --   ]],
  --       {}
  --     )
  --   end,
  --   "n",
  -- },
  -- ["<C-M-space><C-M-n>"] = {
  --   -- function()
  --   --   vim.api.nvim_exec2(
  --   --     [[
  --   -- vsplit
  --   -- e n
  --   -- ]],
  --   --     {}
  --   --   )
  --   -- end,
  --   -- "n",
  -- },
  -- ["<M-q>"] = {
  --   "<C-w>q",
  --   "n",
  --   desc = "Quit current window",
  -- },
  -- ["<M-=>"] = {
  --   function()
  --     require("builtin.window-resize").resize("increase", "horizontal")
  --   end,
  --   "n",
  -- },
  -- ["<M-->"] = {
  --   function()
  --     require("builtin.window-resize").resize("decrease", "horizontal")
  --   end,
  --   "n",
  -- },
  ["M-space><M-k>"] = {
    "<C-w>K",
    { "n", "x" },
    desc = "Move the current window to be at the very top, using the full width of the screen",
  },
  ["M-space><M-j>"] = {
    "<C-w>J",
    { "n", "x" },
    desc = "Move the current window to be at the very bottom, using the full width of the screen",
  },
  ["M-space><M-h>"] = {
    "<C-w>H",
    { "n", "x" },
    desc = "Move the current window to be at the far left, using the full height of the screen",
  },
  ["M-space><M-l>"] = {
    "<C-w>L",
    { "n", "x" },
    desc = "Move the current window to be at the far right, using the full height of the screen",
  },

  --- Window Switching
  ["<C-w><C-w>h"] = { "10<C-w>h", { "n", "x" }, desc = "Goto the leftmost window" },
  ["<C-w><C-w><C-h>"] = { "10<C-w>h", { "n", "x" }, desc = "Goto the leftmost window" },
  ["<C-w><C-w>l"] = { "10<C-w>l", { "n", "x" }, desc = "Goto the rightmost window" },
  ["<C-w><C-w><C-l>"] = { "10<C-w>l", { "n", "x" }, desc = "Goto the rightmost window" },
  ["<C-w><C-w>k"] = { "10<C-w>k", { "n", "x" }, desc = "Goto the topmost window" },
  ["<C-w><C-w><C-k>"] = { "10<C-w>k", { "n", "x" }, desc = "Goto the topmost window" },
  ["<C-w><C-w>j"] = { "10<C-w>j", { "n", "x" }, desc = "Goto the bottommost window" },
  ["<C-w><C-w><C-j>"] = { "10<C-w>j", { "n", "x" }, desc = "Goto the bottommost window" },
  -- Close window
  ["<C-w>C"] = { "<cmd>close!<cr>", { "n", "x" }, desc = ":close!" },
  -- Close floating window
  ["<C-w><C-w>c"] = { "<cmd>fclose<cr>", { "n", "x" }, desc = ":fclose" },
  ["<C-w><C-w>C"] = { "<cmd>fclose!<cr>", { "n", "x" }, desc = ":fclose!" },

  -- Window movement
  -- NOTE: breaking change
  -- Nvim builtin: |CTRL-W_H| 将当前窗口移动到最左边
  -- My choice: buffer swap
  --            <C-W>H 将当前窗口 buffer 与左边窗口 buffer 交换
  --            <C-W><C-W>H 将当前窗口与最左边窗口交换
  --- see  .config/nvim/pack/custom/opt/buffer-swap
  -- ["<C-w>H"] = { },
  -- ["<C-w>L"] = { },
  -- ["<C-w>J"] = { },
  -- ["<C-w>K"] = { },
  -- ["<C-w><C-w>H"] = { },
  -- ["<C-w><C-w>L"] = { },
  -- ["<C-w><C-w>J"] = { },
  -- ["<C-w><C-w>K"] = { },

  --- Register
  -- Nvim buitin: = filter operation
  -- My change: "{reg}= replace register
  -- NOTE: 这是两个完全不相关的功能，只不过 "{reg}=，刚好与原生 ={motion} 冲突，所以做了代理

  -- neovim 原生手动修改寄存器的方法:
  --        :let @/="Hello"
  ["="] = {
    function()
      local clipboard = vim.opt.clipboard:get() --[[@as table<string>]]
      local default_register = '"'
      if vim.tbl_contains(clipboard, "unnamedplus") then
        default_register = "+"
      elseif vim.tbl_contains(clipboard, "unnamed") then
        default_register = "*"
      end

      local register = vim.v.register
      if register == default_register then
        vim.api.nvim_feedkeys("=", "n", false)
      else
        local prompt
        if register:match("%u") ~= nil then
          prompt = "Register [" .. register .. "] append ⇒ "
        else
          prompt = "Register [" .. register .. "] replace ⇒ "
        end
        vim.ui.input({
          prompt = prompt,
          highlight = function(cmdline)
            local ret = {}
            local i = 0
            while i < #cmdline do
              table.insert(ret, { i, i + 1, "WarningMsg" })
              i = i + 1
            end
            return ret
          end,
        }, function(input)
          if not input then
            return
          end
          vim.fn.setreg(register, input)
        end)
      end
    end,
    "n",
  },
  ["<leader>crg"] = {
    function()
      vim.ui.input({
        prompt = "Clear register: ",
      }, function(input)
        if input then
          local reg_str = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"'
          local regs = {}
          local clear_regs = {}
          for c in reg_str:gmatch(".") do
            table.insert(regs, c)
          end
          for c in input:gmatch(".") do
            table.insert(clear_regs, c)
          end

          for _, value in ipairs(clear_regs) do
            if vim.list_contains(regs, value) then
              vim.fn.setreg(value, "")
            end
          end
        end
      end)
    end,
    "n",
    desc = "Clear registers",
  },

  ["gi"] = {
    function()
      local changelist = vim.fn.getchangelist(vim.api.nvim_get_current_buf())
      local idx = changelist[2]
      if idx > 0 then
        return "g;"
      end
      vim.notify("Already at the start change")
    end,
    "n",
    expr = true,
    desc = "Go to [count] older position in change list.",
  },
  ["go"] = {
    function()
      local changelist = vim.fn.getchangelist(vim.api.nvim_get_current_buf())
      local list = changelist[1]
      local idx = changelist[2]
      if idx < #list - 1 then
        return "g,"
      end
      vim.notify("Already at the last change")
    end,
    "n",
    expr = true,
    desc = "Go to [count] newer position in change list.",
  },

  --- Edit
  ["<space><C-v>"] = {
    function()
      local old_ve = vim.wo.virtualedit
      local t_ve = vim.opt_local.virtualedit:get() --[[@as table<string>]]
      local win = vim.api.nvim_get_current_win()
      vim.wo.virtualedit = (vim.list_contains(t_ve, "all") or vim.list_contains(t_ve, "block")) and "none" or "block"
      local id = vim.api.nvim_create_autocmd("OptionSet", {
        pattern = "virtualedit",
        callback = function()
          old_ve = vim.v.option_new
        end,
      })
      vim.api.nvim_create_autocmd("CmdAtom", {
        callback = function(ev)
          if ev.data.type == "visual" then
            vim.wo[win].virtualedit = old_ve
            vim.api.nvim_del_autocmd(id)
            return true
          end
        end,
      })
      vim.cmd("normal! ")
    end,
    "n",
    desc = "[edit]: start visual mode blockwise[temporary]",
  },
  ["<C-space><C-v>"] = {
    function()
      local old_ve = vim.wo.virtualedit
      local t_ve = vim.opt_local.virtualedit:get() --[[@as table<string>]]
      local win = vim.api.nvim_get_current_win()
      vim.wo.virtualedit = (vim.list_contains(t_ve, "all") or vim.list_contains(t_ve, "block")) and "none" or "block"
      local id = vim.api.nvim_create_autocmd("OptionSet", {
        callback = function()
          old_ve = vim.v.option_new
        end,
      })
      vim.api.nvim_create_autocmd("CmdAtom", {
        callback = function(ev)
          if ev.data.type == "visual" then
            vim.wo[win].virtualedit = old_ve
            vim.api.nvim_del_autocmd(id)
            return true
          end
        end,
      })
      vim.cmd("normal! ")
    end,
    "n",
    desc = "[edit]: start visual mode blockwise[temporary]",
  },
  ["<bs>"] = { "s", "n" },

  --- Nop
  ["<space>"] = { "<nop>", "n" },
  ["<tab>"] = { "<nop>", "n" },
  ["<C-W>"] = { "<nop>", "c" },
  ["s"] = { "<nop>", "n" },
  ["a"] = { "<nop>", "n" },
  ["<S-cr>"] = { "<nop>", "n" },
  ["{"] = { "<nop>", "n" },
  ["}"] = { "<nop>", "n" },
}
