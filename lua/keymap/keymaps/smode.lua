return {
  ["<C-space><C-l>"] = {
    function()
      require("custom.plugins.move-select").select_start_end_move("right")
    end,
    "s",
  },
  ["<C-space><C-h>"] = {
    function()
      require("custom.plugins.move-select").select_start_end_move("left")
    end,
    "s",
  },
  ["<C-o>"] = {
    function()
      require("custom.plugins.move-select").select_word_move("right")
    end,
    "s",
  },
  ["<C-i>"] = {
    function()
      require("custom.plugins.move-select").select_word_move("left")
    end,
    "s",
  },
  --- Motion
  ["<M-j>"] = { "<down>", "s" },
  ["<M-k>"] = { "<up>", "s" },
  ["<M-h>"] = { "<left>", "s" },
  ["<M-l>"] = { "<right>", "s" },
  ["<M-S-h>"] = { "<left><left><left>", "s", desc = "3*<left>" },
  ["<M-S-j>"] = { "<down><down><down>", "s", desc = "3*<down>" },
  ["<M-S-k>"] = { "<up><up><up>", "s", desc = "3*<up>" },
  ["<M-S-l>"] = { "<right><right><right>", "s", desc = "3*<right>" },
  ["<M-space><M-h>"] = {
    "<C-G>^<C-G>",
    "s",
    desc = "[motion]: first non-blank character",
  },
  ["<M-space><M-l>"] = {
    "<C-G>g_<C-G>",
    "s",
    desc = "[motion]: last non-blank character",
  },
  ["<M-space><M-space><M-l>"] = { "<End>", "s" },
  ["<M-space><M-space><M-h>"] = { "<Home>", "s" },

  -- Edit
  ["<BS>"] = { " <bs>", "s", desc = "like s" },

  ["<C-left>"] = {
    function()
      require("builtin.expand-select").expand_select_left_word()
    end,
    "s",
    desc = "Expand word[left]",
  },
  ["<C-right>"] = {
    function()
      require("builtin.expand-select").expand_select_right_word()
    end,
    "s",
    desc = "Expand word[right]",
  },

  ["<M-i>"] = {
    function()
      require("builtin.expand-select").expand_select_left_word()
    end,
    "s",
    desc = "Expand word[left]",
  },
  ["<M-o>"] = {
    function()
      require("builtin.expand-select").expand_select_right_word()
    end,
    "s",
    desc = "Expand word[right]",
  },
  ["<M-space><M-i>"] = {
    function()
      require("builtin.expand-select").expand_select_left_word_with_blank()
    end,
    "s",
    desc = "Backward to the end of word",
  },
  ["<M-space><M-o>"] = {
    function()
      require("builtin.expand-select").expand_select_right_word_with_blank()
    end,
    "s",
    desc = "Forword to the start of the word",
  },
}
