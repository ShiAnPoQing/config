vim.g.mapleader = ";"
vim.g.maplocalleader = "\\"

local mode_pending_load_modules = {
  ["no"] = "keymap.keymaps.omode",
  ["i"] = "keymap.keymaps.imode",
  ["io"] = "keymap.keymaps.iomode",
  ["s"] = "keymap.keymaps.smode",
  ["c"] = "keymap.keymaps.cmode",
  ["x"] = "keymap.keymaps.xmode",
}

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
    my.keymaps.set(require(pending))
    mode_pending_load_modules[mode] = nil
  end,
})

vim.api.nvim_create_autocmd("TermEnter", {
  once = true,
  callback = function()
    my.keymaps.set(require("keymap.keymaps.tmode"))
  end,
})

my.autocmd.create("MyModeEnter:io", {
  callback = function()
    local pending = mode_pending_load_modules["io"]
    if not pending then
      return
    end
    my.keymaps.set(require(pending))
    mode_pending_load_modules["io"] = nil
  end,
})

local paths = {
  -- "dir",
  "nmode",
  "buffer",
  "insert-line",
  "misc",
  "move",
  "paste",
  "search",
  "tabpage",
  "word-move",
  "test",
}

for _, path in ipairs(paths) do
  local ok, keymaps = pcall(require, "keymap.keymaps." .. path)
  if ok then
    my.keymaps.set(keymaps)
  end
end

my.keymaps.del({ ["in"] = { "x", "o" } })
