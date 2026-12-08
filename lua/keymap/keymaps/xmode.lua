return {
  --- Motion
  ["i"] = {
    function()
      my.win.cursor.motion.VISUAL.word_start(-vim.v.count1)
    end,
    "x",
    desc = "[motion]: backward word start",
  },
  ["o"] = {
    function()
      my.win.cursor.motion.VISUAL.word_end(vim.v.count1)
    end,
    "x",
    desc = "[motion]: forward word end",
  },
  ["<space>i"] = {
    function()
      my.win.cursor.motion.VISUAL.word_end(-vim.v.count1)
    end,
    "x",
    desc = "[motion]: backward word end",
  },
  ["<space>o"] = {
    function()
      my.win.cursor.motion.VISUAL.word_start(vim.v.count1)
    end,
    "x",
    desc = "[motion]: forward word start",
  },
  ["<space>j"] = {
    function()
      my.win.cursor.motion.VISUAL.paragraph_end(vim.v.count1)
    end,
    "x",
    desc = "[motion]: forward paragraph end",
  },
  ["<space><space>k"] = {
    function()
      my.win.cursor.motion.VISUAL.paragraph_end(-vim.v.count1)
    end,
    "x",
    desc = "[motion]: backward paragraph end",
  },
  ["<space>k"] = {
    function()
      my.win.cursor.motion.VISUAL.paragraph_start(-vim.v.count1)
    end,
    "x",
    desc = "[motion]: backward paragraph start",
  },
  ["<space><space>j"] = {
    function()
      my.win.cursor.motion.VISUAL.paragraph_start(vim.v.count1)
    end,
    "x",
    desc = "[motion]: forward paragraph start",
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
  ["y"] = {
    function()
      return my.operator.yank()
    end,
    "x",
    expr = true,
    desc = "[operator]: yank",
  },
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
}
