-- {motion}
--    1.string/expr: "h", "j", "k", "l", "<cmd>normal! v{textobject}<cr>"
--    2.feedkeys("viw", "nx", false)

--- 兼容 visual block 模式
local function visual_mode_textobject(textobject)
  local mode = vim.api.nvim_get_mode().mode
  if mode == "" then
    local cursor = vim.api.nvim_win_get_cursor(0)
    vim.api.nvim_feedkeys(textobject .. vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "nx", false)
    local start_row = unpack(vim.api.nvim_buf_get_mark(0, "<"))
    local end_row = unpack(vim.api.nvim_buf_get_mark(0, ">"))

    vim.api.nvim_win_set_cursor(0, { start_row, cursor[2] })
    vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<C-v>", true, false, true), "nx", false)
    vim.api.nvim_win_set_cursor(0, { end_row, cursor[2] })
  else
    vim.api.nvim_feedkeys(textobject, "nx", false)
  end
end

return {
  -- Insert
  ["<space>w"] = {
    "<Cmd>lua my.insert.VISUAL.line_start(vim.v.count1)<Cr>",
    "x",
    desc = "[insert]: current line start [count] insert",
  },
  ["<space>e"] = {
    "<Cmd>lua my.insert.VISUAL.line_end(vim.v.count1)<Cr>",
    "x",
    desc = "[insert]: current line end [count] insert",
  },
  --- Motion
  ["i"] = {
    function()
      my.win.cursor.motion.VISUAL.word_start(0, -vim.v.count1)
    end,
    "x",
    desc = "[motion]: backward word start",
  },
  ["I"] = {
    function()
      my.win.cursor.motion.VISUAL.WORD_start(0, -vim.v.count1)
    end,
    "x",
    desc = "[motion]: backward WORD start",
  },
  ["o"] = {
    function()
      my.win.cursor.motion.VISUAL.word_end(0, vim.v.count1)
    end,
    "x",
    desc = "[motion]: forward word end",
  },
  ["O"] = {
    function()
      my.win.cursor.motion.VISUAL.WORD_end(0, vim.v.count1)
    end,
    "x",
    desc = "[motion]: forward WORD end",
  },
  ["<space>i"] = {
    function()
      my.win.cursor.motion.VISUAL.word_end(0, -vim.v.count1)
    end,
    "x",
    desc = "[motion]: backward word end",
  },
  ["<space>I"] = {
    function()
      my.win.cursor.motion.VISUAL.WORD_end(0, -vim.v.count1)
    end,
    "x",
    desc = "[motion]: backward WORD end",
  },
  ["<S-space>I"] = {
    function()
      my.win.cursor.motion.VISUAL.WORD_end(0, -vim.v.count1)
    end,
    "x",
    desc = "[motion]: backward WORD end",
  },
  ["<space>o"] = {
    function()
      my.win.cursor.motion.VISUAL.word_start(0, vim.v.count1)
    end,
    "x",
    desc = "[motion]: forward word start",
  },
  ["<space>O"] = {
    function()
      my.win.cursor.motion.VISUAL.WORD_start(0, vim.v.count1)
    end,
    "x",
    desc = "[motion]: forward WORD start",
  },
  ["<S-space>O"] = {
    function()
      my.win.cursor.motion.VISUAL.WORD_start(0, vim.v.count1)
    end,
    "x",
    desc = "[motion]: forward WORD start",
  },
  ["<space>j"] = {
    function()
      my.win.cursor.motion.VISUAL.paragraph_end(0, vim.v.count1)
    end,
    "x",
    desc = "[motion]: forward paragraph end",
  },
  ["<space><space>k"] = {
    function()
      my.win.cursor.motion.VISUAL.paragraph_end(0, -vim.v.count1)
    end,
    "x",
    desc = "[motion]: backward paragraph end",
  },
  ["<space>k"] = {
    function()
      my.win.cursor.motion.VISUAL.paragraph_start(0, -vim.v.count1)
    end,
    "x",
    desc = "[motion]: backward paragraph start",
  },
  ["<space><space>j"] = {
    function()
      my.win.cursor.motion.VISUAL.paragraph_start(0, vim.v.count1)
    end,
    "x",
    desc = "[motion]: forward paragraph start",
  },
  ["<space>h"] = {
    "<cmd>lua my.win.cursor.motion.VISUAL.non_blank_line_start(0, 0)<cr>",
    "x",
    desc = "[motion]: non-blank line start",
  },
  ["<space>l"] = {
    "<cmd>lua my.win.cursor.motion.VISUAL.non_blank_line_end(0, 0)<cr>",
    "x",
    desc = "[motion]: non-blank line end",
  },
  ["<space><space>h"] = {
    "<cmd>lua my.win.cursor.motion.VISUAL.line_start(0, 0)<cr>",
    "x",
    desc = "[motion]: line start",
  },
  ["<space><space>l"] = {
    "<cmd>lua my.win.cursor.motion.VISUAL.line_end(0, 0)<cr>",
    "x",
    desc = "[motion]: line end",
  },

  -- Operator
  ["Y"] = {
    function()
      return my.operator.yank()
    end,
    "x",
    expr = true,
    desc = "[operator]: Yank",
  },
  -- ["y"] = {
  --   function()
  --     return my.operator.yank()
  --   end,
  --   "x",
  --   expr = true,
  --   desc = "[operator]: yank",
  -- },
  ["d"] = {
    function()
      return my.operator.delete()
    end,
    "x",
    expr = true,
    desc = "[operator]: delete",
  },
  ["-"] = {
    function()
      return my.operator.join()
    end,
    "x",
    expr = true,
    desc = "[operator]: join",
  },
  ["g-"] = {
    function()
      return my.operator.join({ only_join = true })
    end,
    "x",
    expr = true,
    desc = "[operator]: join",
  },
  ["gU"] = {
    function()
      return my.operator.uppercase()
    end,
    "x",
    expr = true,
    desc = "[operator]: uppercase",
  },
  ["gu"] = {
    function()
      return my.operator.lowercase()
    end,
    "x",
    expr = true,
    desc = "[operator]: lowercase",
  },

  --- Start Insert Mode
  ["<space>W"] = {
    function()
      local count = vim.v.count1
      vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<esc>", true, false, true), "nx", true)
      local start_row = unpack(vim.api.nvim_buf_get_mark(0, "<"))
      return start_row .. "G" .. count .. "I"
    end,
    "x",
    expr = true,
  },
  ["<space>E"] = {
    function()
      local count = vim.v.count1
      vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<esc>", true, true, true), "nx", true)
      local end_row, end_col = unpack(vim.api.nvim_buf_get_mark(0, ">"))
      vim.api.nvim_win_set_cursor(0, { end_row, end_col })
      vim.api.nvim_feedkeys(count .. "A", "n", false)
    end,
    "x",
  },
  ["<space><space>W"] = {
    function()
      local count = vim.v.count1
      return "<esc>" .. count .. "gI"
    end,
    "x",
    expr = true,
  },
  ["<space><space>E"] = {
    function()
      local count = vim.v.count1
      return "<esc>$" .. count .. "a"
    end,
    "x",
    expr = true,
  },

  ["ei"] = { "aw", "x", desc = "[textobject]: outer word" },
  ["wi"] = { "iw", "x", desc = "[textobject]: inner word" },
  ["eI"] = { "aW", "x", desc = "[textobject]: outer WORD" },
  ["wI"] = { "iW", "x", desc = "[textobject]: inner WORD" },
  ["eo"] = { "aw", "x", desc = "[textobject]: outer word" },
  ["wo"] = { "iw", "x", desc = "[textobject]: inner word" },
  ["eO"] = { "aW", "x", desc = "[textobject]: outer WORD" },
  ["wO"] = { "iW", "x", desc = "[textobject]: inner WORD" },
  ["e["] = { "a[", "x", desc = "[textobject]: outer []" },
  ["w["] = { "i[", "x", desc = "[textobject]: inner []" },
  ["e]"] = { "a]", "x", desc = "[textobject]: outer []" },
  ["w]"] = { "i]", "x", desc = "[textobject]: inner []" },
  ["e{"] = { "a}", "x", desc = "[textobject]: outer {}" },
  ["w{"] = { "i}", "x", desc = "[textobject]: inner {}" },
  ["e}"] = { "a}", "x", desc = "[textobject]: outer {}" },
  ["w}"] = { "i}", "x", desc = "[textobject]: inner {}" },
  ["e("] = { "a)", "x", desc = "[textobject]: outer ()" },
  ["w("] = { "i)", "x", desc = "[textobject]: inner ()" },
  ["e)"] = { "a)", "x", desc = "[textobject]: outer ()" },
  ["w)"] = { "i)", "x", desc = "[textobject]: inner ()" },
  ["e>"] = { "a>", "x", desc = "[textobject]: outer <>" },
  ["w>"] = { "i>", "x", desc = "[textobject]: inner <>" },
  ["e<"] = { "a>", "x", desc = "[textobject]: outer <>" },
  ["w<"] = { "i>", "x", desc = "[textobject]: inner <>" },
  ['e"'] = { 'a"', "x", desc = '[textobject]: outer ""' },
  ['w"'] = { 'i"', "x", desc = '[textobject]: inner ""' },
  ["e'"] = { "a'", "x", desc = "[textobject]: outer ''" },
  ["w'"] = { "i'", "x", desc = "[textobject]: inner ''" },
  ["e`"] = { "a`", "x", desc = "[textobject]: outer ``" },
  ["w`"] = { "i`", "x", desc = "[textobject]: inner ``" },
  ["et"] = { "at", "x", desc = "[textobject]: outer tag block" },
  ["wt"] = { "it", "x", desc = "[textobject]: inner tag block" },
  ["wl"] = { "^og_", "x", desc = "[textobject]: inner line" },
  ["es"] = {
    function()
      visual_mode_textobject("as")
    end,
    "x",
    desc = "[textobject]: outer sentence",
  },
  ["ws"] = {
    function()
      visual_mode_textobject("is")
    end,
    "x",
    desc = "[textobject]: inner sentence",
  },
  ["ep"] = {
    function()
      visual_mode_textobject("ap")
    end,
    "x",
    desc = "[textobject]: outer paragraph",
  },
  ["wp"] = {
    function()
      visual_mode_textobject("ip")
    end,
    "x",
    desc = "[textobject]: inner paragraph",
  },
  ["ea"] = {
    "vggVG",
    "x",
    desc = "[textobject]: all buffer",
  },
  ["wa"] = {
    "vgovG$",
    "x",
    desc = "[textobject]: all buffer",
  },
  --- /usr/share/nvim/runtime/lua/vim/_core/defaults.lua
  --- an
  ["en"] = {
    function()
      if vim.treesitter.get_parser(nil, nil, { error = false }) then
        require("vim.treesitter._select").select_parent(vim.v.count1)
      else
        vim.lsp.buf.selection_range(vim.v.count1)
      end
    end,
    "x",
    desc = "[textobject]: outer treesitter node",
  },
  ["wn"] = {
    function()
      if vim.treesitter.get_parser(nil, nil, { error = false }) then
        require("vim.treesitter._select").select_child(vim.v.count1)
      else
        vim.lsp.buf.selection_range(-vim.v.count1)
      end
    end,
    "x",
    desc = "[textobject]: inner treesitter node",
  },
  --- Edit
  ["sv"] = {
    function()
      local mode = vim.api.nvim_get_mode().mode
      local v = vim.opt_local.virtualedit:get() --[[@as table<string>]]

      vim.api.nvim_create_autocmd("CmdAtom", {
        callback = function(ev)
          if ev.data.type == "visual" then
            return true
          end
        end,
      })

      if mode == "" then
        if vim.list_contains(v, "block") then
          vim.wo.virtualedit = "none"
        end
      end
    end,
    "x",
    desc = "[edit]: swith virtualedit[temporary]",
  },
  ["<bs>"] = { "c", "x" },
  --- Nop
  ["<space>"] = { "<nop>", "x" },
  ["s"] = { "<nop>", "x" },
  ["{"] = { "<nop>", "x" },
  ["}"] = { "<nop>", "x" },
}
