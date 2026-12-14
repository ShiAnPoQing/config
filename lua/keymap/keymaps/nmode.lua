--- @type table<string, my.keymap2.set._Spec>
return {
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
}
