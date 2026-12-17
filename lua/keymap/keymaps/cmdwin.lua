--- @type table<string, boolean>
local cmdwin_types = { [":"] = true, ["/"] = true, ["?"] = true }

--- 0:
---  1. no cmdwin: open cmdwin
---  2. has cmdwin:
---     1. in cmdwin:
---        1. same type: close cmdwin
---        2. not same type: switch cmdwin
---     2. not in cmdwin:
---        1. same type: focus cmdwin
---        2. not same type: switch cmdwin and focus cmdwin
--- 1: for exmode
---
--- 2:
---  1. no cmdwin: open cmdwin
---  2. has cmdwin:
---     1. in cmdwin:
---        1. same type: like 0
---        2. not same type: like 0
---     2. not in cmdwin:
---        1. same type: colse cmdwin
---        2. not same type: like 0
--- @param cmdwintype ":"|"?"|"/"
local function toggle_cmdwin(cmdwintype)
  assert(cmdwin_types[cmdwintype], "cmdwin: unknown type: " .. tostring(cmdwintype))
  local count = vim.v.count
  local tabpages = vim.api.nvim_list_tabpages()
  local cmdwin
  for i = 1, #tabpages do
    local tabpage = tabpages[i]
    local wins = vim.api.nvim_tabpage_list_wins(tabpage)
    for _, win in ipairs(wins) do
      local type = vim.fn.win_gettype(win)
      if type == "command" then
        cmdwin = win
        break
      end
    end
  end
  if cmdwin then
    local current_cmdwintype = vim.fn.getcmdwintype()
    vim.api.nvim_win_close(cmdwin, true)
    if current_cmdwintype == cmdwintype then
      return
    end
  end
  local splitkeep = vim.o.splitkeep
  local open_cmdwin_keys =
    string.format("%s%sq%s", vim.keycode("<cmd>set splitkeep=screen<cr>"), count == 0 and "" or count, cmdwintype)
  if splitkeep ~= "screen" then
    vim.api.nvim_create_autocmd("CmdwinLeave", {
      callback = function()
        vim.schedule(function()
          vim.o.splitkeep = splitkeep
        end)
        return true
      end,
    })
  end
  vim.api.nvim_feedkeys(open_cmdwin_keys, "n", false)
end

return {
  ["<C-8>"] = {
    function()
      vim.print(vim.fn.getcmdwintype())
      -- my.cmdwin.close({ tab = 0, type = ":" })
    end,
    "n",
  },
  ["q:"] = {
    function()
      my.cmdwin.toggle(":")
    end,
    { "n", "x" },
    exclude_ft = { "pager", "qf", "buflist" },
    desc = "[q:]Toggle the command-line window",
  },
  ["q/"] = {
    function()
      my.cmdwin.toggle("/")
      -- toggle_cmdwin("/")
    end,
    { "n", "x" },
    exclude_ft = { "pager", "qf", "buflist" },
    desc = "[q/]Toggle the command-line window",
  },
  ["q?"] = {
    function()
      my.cmdwin.toggle("?")
    end,
    { "n", "x" },
    exclude_ft = { "pager", "qf", "buflist" },
    desc = "[q/]Toggle the command-line window",
  },
}
