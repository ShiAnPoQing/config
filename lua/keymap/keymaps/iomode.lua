return {
  ["wi"] = {
    function()
      local operator = my.v.ioperator
      if operator == "y" then
        my.edit.INSERT.yank_cword()
      elseif operator == "d" then
        my.edit.INSERT.delete_cword(true)
      end
    end,
    "io",
  },
  ["<M-y>"] = {
    function()
      local operator = my.v.ioperator
      if operator == "y" then
        my.edit.INSERT.yank_line(0)
      elseif operator == "d" then
      end
    end,
    "io",
  },
  ["<M-w><M-i>"] = {
    function()
      local operator = my.v.ioperator
      if operator == "y" then
        my.edit.INSERT.yank_cword()
      elseif operator == "d" then
        my.edit.INSERT.delete_cword(true)
      end
    end,
    "io",
  },
  ["<M-o>"] = {
    function()
      local operator = my.v.ioperator
      if operator == "y" then
        my.edit.INSERT.yank_to_word_end(1)
      elseif operator == "d" then
        my.edit.INSERT.delete_to_forward_word_end()
      end
    end,
    "io",
  },
  ["o"] = {
    function()
      local operator = my.v.ioperator
      if operator == "y" then
        my.edit.INSERT.yank_to_word_end(1)
      elseif operator == "d" then
        my.edit.INSERT.delete_to_forward_word_end()
      end
    end,
    "io",
  },
  ["<M-i>"] = {
    function()
      local operator = my.v.ioperator
      if operator == "y" then
        my.edit.INSERT.yank_to_word_start(-1)
      elseif operator == "d" then
        my.edit.INSERT.delete_to_backward_word_start()
      end
    end,
    "io",
  },
  ["i"] = {
    function()
      local operator = my.v.ioperator
      if operator == "y" then
        my.edit.INSERT.yank_to_word_start(-1)
      elseif operator == "d" then
        my.edit.INSERT.delete_to_backward_word_start()
      end
    end,
    "io",
  },
  ["<M-space><M-i>"] = {
    function()
      local operator = my.v.ioperator
      if operator == "y" then
        my.edit.INSERT.yank_to_word_end(-1)
      elseif operator == "d" then
        my.edit.INSERT.delete_to_backward_word_end()
      end
    end,
    "io",
  },
  ["<space>i"] = {
    function()
      local operator = my.v.ioperator
      if operator == "y" then
        my.edit.INSERT.yank_to_word_end(-1)
      elseif operator == "d" then
        my.edit.INSERT.delete_to_backward_word_end()
      end
    end,
    "io",
  },
  ["<M-space><M-o>"] = {
    function()
      local operator = my.v.ioperator
      if operator == "y" then
        my.edit.INSERT.yank_to_word_end(1)
      elseif operator == "d" then
        my.edit.INSERT.delete_to_forward_word_start()
      end
    end,
    "io",
  },
  ["<space>o"] = {
    function()
      local operator = my.v.ioperator
      if operator == "y" then
        my.edit.INSERT.yank_to_word_end(1)
      elseif operator == "d" then
        my.edit.INSERT.delete_to_forward_word_start()
      end
    end,
    "io",
  },
  ["<M-space><M-h>"] = {
    function()
      local operator = my.v.ioperator
      if operator == "y" then
        my.edit.INSERT.yank_to_non_blank_line_start(0)
      elseif operator == "d" then
      end
    end,
    "io",
  },
  ["<M-space><M-l>"] = {
    function()
      local operator = my.v.ioperator
      if operator == "y" then
        my.edit.INSERT.yank_to_non_blank_line_end(0)
      elseif operator == "d" then
      end
    end,
    "io",
  },
  ["<M-space><M-space><M-h>"] = {
    function()
      local operator = my.v.ioperator
      if operator == "y" then
        my.edit.INSERT.yank_to_line_start(0)
      elseif operator == "d" then
      end
    end,
    "io",
  },
  ["<M-space><M-space><M-l>"] = {
    function()
      local operator = my.v.ioperator
      if operator == "y" then
        my.edit.INSERT.yank_to_line_end(0)
      elseif operator == "d" then
      end
    end,
    "io",
  },
}
