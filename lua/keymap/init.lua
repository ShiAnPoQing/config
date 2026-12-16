vim.g.mapleader = ";"
vim.g.maplocalleader = "\\"

vim.api.nvim_create_autocmd("TermEnter", {
  once = true,
  callback = function()
    my.keymap2.set(require("keymap.keymaps.terminal"))
  end,
})

local mode_pending_load_modules = {
  ["no"] = "keymap.keymaps.omode",
  ["i"] = "keymap.keymaps.imode",
  ["io"] = "keymap.keymaps.iomode",
  ["s"] = "keymap.keymaps.smode",
  ["c"] = "keymap.keymaps.cmode",
  ["x"] = "keymap.keymaps.xmode",
}

my.autocmd.create("MyModeEnter:io", {
  callback = function()
    local pending = mode_pending_load_modules["io"]
    if not pending then
      return
    end
    my.keymap2.set(require(pending))
    mode_pending_load_modules["io"] = nil
  end,
})

vim.api.nvim_create_autocmd("ModeChanged", {
  callback = function()
    if vim.tbl_isempty(mode_pending_load_modules) then
      mode_pending_load_modules = nil
      return true
    end
    local mode = vim.v.event.new_mode --[[@as string]]
    if vim.list_contains({ "v", "V", "" }, mode) then
      mode = "x"
    end
    local pending = mode_pending_load_modules[mode]
    if not pending then
      return
    end
    my.keymap2.set(require(pending))
    mode_pending_load_modules[mode] = nil
  end,
})

local paths = {
  -- "test",
  -- "dir",
  "nmode",
  "buffer",
  "file",
  "insert-line",
  "misc",
  "move",
  "nop",
  "paste",
  "search",
  "start-insert-mode",
  "tabpage",
  "tagstack",
  "textobject",
  "window",
  "word-move",
  "test",
  "cmdwin",
  "multicursor",
}

for _, path in ipairs(paths) do
  local ok, keymaps = pcall(require, "keymap.keymaps." .. path)
  if ok then
    my.keymap2.set(keymaps)
  end
end
my.keymap2.del({
  ["in"] = { "x", "o" },
})
