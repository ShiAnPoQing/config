return {
  ["<M-j>"] = { "<down>", "c" },
  ["<M-k>"] = { "<up>", "c" },
  ["<M-h>"] = { "<left>", "c" },
  ["<M-l>"] = { "<right>", "c" },
  ["<M-S-h>"] = { "<left><left><left>", "c" },
  ["<M-S-j>"] = { "<down><down><down>", "c" },
  ["<M-S-k>"] = { "<up><up><up>", "c" },
  ["<M-S-l>"] = { "<right><right><right>", "c" },
  ["<M-space><M-h>"] = {
    function()
      my.win.cursor.motion.COMMAND.line_first_non_blank_character()
    end,
    "c",
    desc = "[motion]: first non-blank character",
  },
  ["<M-space><M-l>"] = {
    function()
      my.win.cursor.motion.COMMAND.line_last_non_blank_character()
    end,
    "c",
    desc = "[motion]: last non-blank character",
  },
  ["<M-space><M-space><M-l>"] = {
    "<End>",
    "c",
    desc = "[motion]: <end>",
  },
  ["<M-space><M-space><M-h>"] = {
    "<Home>",
    "c",
    desc = "[motion]: <home>",
  },
  ["<M-i>"] = {
    function()
      my.win.cursor.motion.COMMAND.backward_word_start()
    end,
    "c",
    desc = "[motion]: backward word start",
  },
  ["<M-o>"] = {
    function()
      my.win.cursor.motion.COMMAND.forward_word_end()
    end,
    "c",
    desc = "[motion]: forward word end",
  },
  ["<M-space><M-i>"] = {
    function()
      my.win.cursor.motion.COMMAND.backward_word_end()
    end,
    "c",
    desc = "[motion]: backward word end",
  },
  ["<M-space><M-o>"] = {
    function()
      my.win.cursor.motion.COMMAND.forward_word_start()
    end,
    "c",
    desc = "[motion]: forward word start",
  },
  ["<M-S-i>"] = {
    function()
      my.win.cursor.motion.COMMAND.backward_WORD_start()
    end,
    "c",
    desc = "[motion]: backward WORD start",
  },
  ["<M-S-o>"] = {
    function()
      my.win.cursor.motion.COMMAND.forward_WORD_end()
    end,
    "c",
    desc = "[motion]: forward WORD end",
  },
  ["<M-space><M-S-i>"] = {
    function()
      my.win.cursor.motion.COMMAND.backward_WORD_end()
    end,
    "c",
    desc = "[motion]: backward WORD end",
  },
  ["<M-space><M-S-o>"] = {
    function()
      my.win.cursor.motion.COMMAND.forward_WORD_end()
    end,
    "c",
    desc = "[motion]: forward WORD end",
  },
  ["<M-S-space><M-S-i>"] = {
    function()
      my.win.cursor.motion.COMMAND.backward_WORD_end()
    end,
    "c",
    desc = "[motion]: backward WORD end",
  },
  ["<M-S-space><M-S-o>"] = {
    function()
      my.win.cursor.motion.COMMAND.forward_WORD_end()
    end,
    "c",
    desc = "[motion]: forward WORD end",
  },

  ["<S-BS>"] = { "<Del>", "c", desc = "[edit]: delete cursor right character" },
  ["<C-bs>"] = {
    function()
      my.edit["c"].delete_cword(true)
    end,
    "c",
    desc = "[edit]: delete cword(backward)",
  },
  ["<M-BS>"] = {
    function()
      my.edit["c"].delete_cword()
    end,
    "c",
    desc = "[edit]: delete cword(forward)",
  },
  ["<C-S-BS>"] = {
    function()
      my.edit["c"].delete_cWORD(true)
    end,
    "c",
    desc = "[edit]: delete cWORD(backward)",
  },
  ["<M-S-BS>"] = {
    function()
      my.edit["c"].delete_cWORD()
    end,
    "c",
    desc = "[edit]: delete cWORD(forward)",
  },
  ["<C-i>"] = {
    "<C-w>",
    "c",
    desc = "[edit]: delete to backward word start",
  },
  ["<C-o>"] = {
    function()
      my.edit["c"].delete_to_forward_word_end()
    end,
    "c",
    desc = "[edit]: delete to forward word end",
  },
  ["<C-S-i>"] = {
    function()
      my.edit["c"].delete_to_backward_WORD_start()
    end,
    "c",
    desc = "[edit]: delete to backward WORD start",
  },
  ["<C-S-o>"] = {
    function()
      my.edit["c"].delete_to_forward_WORD_end()
    end,
    "c",
    desc = "[edit]: delete to forward WORD end",
  },
  ["<C-space><C-i>"] = {
    function()
      my.edit["c"].delete_to_backward_word_end()
    end,
    "c",
    desc = "[edit]: delete to backward word end",
  },
  ["<C-space><C-o>"] = {
    function()
      my.edit["c"].delete_to_forward_word_start()
    end,
    "c",
    desc = "[edit]: delete to forward word start",
  },
  ["<C-space><C-S-i>"] = {
    function()
      my.edit["c"].delete_to_backward_WORD_end()
    end,
    "c",
    desc = "[edit]: delete to backward WORD end",
  },
  ["<C-S-space><C-S-i>"] = {
    function()
      my.edit["c"].delete_to_backward_WORD_end()
    end,
    "c",
    desc = "[edit]: delete to backward WORD end",
  },
  ["<C-space><C-S-O>"] = {
    function()
      my.edit["c"].delete_to_forward_WORD_start()
    end,
    "c",
    desc = "[edit]: delete to forward WORD start",
  },
  ["<C-S-space><C-S-O>"] = {
    function()
      my.edit["c"].delete_to_forward_WORD_start()
    end,
    "c",
    desc = "[edit]: delete to forward WORD start",
  },
  -- ["<C-space><C-u>"] = {
  --   function()
  --     require("builtin.cmdline").delete_to_first_character()
  --   end,
  --   "c",
  --   desc = "Delete up to the first character of the current line",
  -- },
  -- ["<M-space><M-u>"] = {
  --   function()
  --     require("builtin.cmdline").delete_to_last_character()
  --   end,
  --   "c",
  --   desc = "Delete up to the last character of the current line",
  -- },
  ["<C-space><C-h>"] = {
    function()
      my.edit["c"].delete_to_line_first_non_blank_character()
    end,
    "c",
    desc = "[edit]: delete to first non-blank character(smart)",
  },
  ["<C-space><C-l>"] = {
    function()
      my.edit["c"].delete_to_line_last_non_blank_character()
    end,
    "c",
    desc = "[edit]: delete to last non-blank character(smart)",
  },
  ["<C-space><C-space><C-h>"] = {
    function()
      my.edit["c"].delete_to_line_first_character()
    end,
    "c",
    desc = "[edit]: delete to first character",
  },
  ["<C-space><C-space><C-l>"] = {
    function()
      my.edit["c"].delete_to_line_last_character()
    end,
    "c",
    desc = "[edit]: delete to last character",
  },
  ["<C-space><C-space><C-S-h>"] = {
    function()
      my.edit["c"].delete_to_line_first_character()
    end,
    "c",
    desc = "[edit]: delete to first character",
  },
  ["<C-space><C-space><C-S-l>"] = {
    function()
      my.edit["c"].delete_to_line_last_character()
    end,
    "c",
    desc = "[edit]: delete to last character",
  },
  ["<C-u>"] = {
    function()
      my.edit["c"].delete_to_line_first_character()
    end,
    "c",
    desc = "[edit]: delete to first character",
  },
  ["<M-u>"] = {
    function()
      my.edit["c"].delete_to_line_last_character()
    end,
    "c",
    desc = "[edit]: delete to last character",
  },
}
