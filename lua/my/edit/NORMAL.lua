--- @class my.edit.NORMAL
local M = {}

--- @param count integer
function M.move_line(count)
  vim.validate("count", count, "number")
  count = math.floor(count)
  if count == 0 then
    error("my.edit.move_line(): count cannot be 0", 2)
    return
  end
  local buf = vim.api.nvim_get_current_buf()
  local modifiable = vim.api.nvim_get_option_value("modifiable", { buf = buf })
  if not modifiable then
    return
  end
  local win = vim.api.nvim_get_current_win()
  local line_count = vim.api.nvim_buf_line_count(buf)
  local row, col = unpack(vim.api.nvim_win_get_cursor(win))
  local lines = vim.api.nvim_buf_get_lines(buf, row - 1, row, false)

  if count < 0 then
    if row == 1 then
      return
    end
    count = math.max(-(row - 1), count)
    local new_row = row + count
    vim.api.nvim_buf_set_lines(buf, row - 1, row, false, {})
    vim.api.nvim_buf_set_lines(buf, new_row - 1, new_row - 1, false, lines)
    vim.api.nvim_win_set_cursor(win, { new_row, col })
  else
    if row == line_count then
      return
    end
    count = math.min(line_count - row, count)
    local new_row = row + count
    vim.api.nvim_buf_set_lines(buf, new_row, new_row, false, lines)
    vim.api.nvim_buf_set_lines(buf, row - 1, row, false, {})
    vim.api.nvim_win_set_cursor(win, { new_row, col })
  end
end

--- @class my.edit.NORMAL.start_visual.Opts
--- @field on_leave? fun(ctx)

local visual_modes = { char = "v", line = "V", block = "" }

--- @param mode "char"|"line"|"block"
--- @param opts? my.edit.NORMAL.start_visual.Opts
function M.start_visual(mode, opts)
  vim.validate("mode", mode, "string")
  vim.validate("opts", opts, "table", true)
  opts = opts or {}
  local key = visual_modes[mode]
  if not key then
    error("my.edit.NORMAL.start_visual(): mode must be one of {'char' 'line', 'block'}", 2)
  end
  local on_leave = opts.on_leave
  if on_leave then
    if not type(on_leave) == "function" then
      error("my.edit.NORMAL.start_visual(): on_leave must be a function", 2)
    end
    vim.api.nvim_create_autocmd("CmdAtom", {
      callback = function(ev)
        if ev.data.type == "visual" then
          my.util.try(on_leave)
          return true
        end
      end,
    })
  end
  vim.cmd(string.format("normal! %s", key))
end

--- @param mode "char"|"line"|"block"
--- @param opts table<string, any>
function M.start_visual_with_options(mode, opts)
  vim.validate("mode", mode, "string")
  vim.validate("opts", opts, "table")
  local key = visual_modes[mode]
  if not key then
    error("my.edit.NORMAL.start_visual_with_options(): opts.type must be one of {'char' 'line', 'block'}", 2)
  end
  opts = vim.deepcopy(opts)
  local old_options = {}
  for k, v in pairs(opts) do
    old_options[k] = vim.api.nvim_get_option_value(k, { scope = "local" })
    vim.api.nvim_set_option_value(k, v, { scope = "local" })
  end
  local id = vim.api.nvim_create_autocmd("OptionSet", {
    callback = function(ev)
      if old_options[ev.match] ~= nil then
        old_options[ev.match] = vim.v.option_new
      end
    end,
  })
  vim.api.nvim_create_autocmd("CmdAtom", {
    callback = function(ev)
      if ev.data.type == "visual" then
        for k, v in pairs(old_options) do
          vim.api.nvim_set_option_value(k, v, { scope = "local" })
        end
        vim.api.nvim_del_autocmd(id)
        return true
      end
    end,
  })
  vim.cmd(string.format("normal! %s", key))
end

--- @class my.edit.NORMAL.start_insert.Opts
--- @field on_leave? fun(ctx)

local insert_modes = { insert = "i", append = "a" }

--- @param mode "insert"|"append"
--- @param opts? my.edit.NORMAL.start_insert.Opts
function M.start_insert(mode, opts)
  vim.validate("mode", mode, "string")
  vim.validate("opts", opts, "table", true)
  local key = insert_modes[mode]
  if not key then
    error("my.edit.NORMAL.start_insert(): mode must be one of {'insert', 'append'}", 2)
  end
  opts = opts or {}
  local on_leave = opts.on_leave
  if on_leave then
    if not type(on_leave) == "function" then
      error("my.edit.NORMAL.start_insert(): on_leave must be a function", 2)
    end
    vim.api.nvim_create_autocmd("CmdAtom", {
      callback = function(ev)
        if ev.data.type == "insert" then
          my.util.try(on_leave)
          return true
        end
      end,
    })
  end
  vim.api.nvim_feedkeys(key, "n", false)
end

--- @param mode "insert"|"append"
--- @param opts table<string, any>
function M.start_insert_with_options(mode, opts)
  vim.validate("mode", mode, "string")
  vim.validate("opts", opts, "table")
  local key = insert_modes(mode)
  if not key then
    error("my.edit.NORMAL.start_insert_with_options(): mode must be one of {'insert', 'append'}", 2)
  end
  opts = vim.deepcopy(opts)
  local old_options = {}
  for k, v in pairs(opts) do
    old_options[k] = vim.api.nvim_get_option_value(k, { scope = "local" })
    vim.api.nvim_set_option_value(k, v, { scope = "local" })
  end
  local id = vim.api.nvim_create_autocmd("OptionSet", {
    callback = function(ev)
      if old_options[ev.match] ~= nil then
        old_options[ev.match] = vim.v.option_new
      end
    end,
  })
  vim.api.nvim_create_autocmd("CmdAtom", {
    callback = function(ev)
      if ev.data.type == "insert" then
        for k, v in pairs(old_options) do
          vim.api.nvim_set_option_value(k, v, { scope = "local" })
        end
        vim.api.nvim_del_autocmd(id)
        return true
      end
    end,
  })
  vim.api.nvim_feedkeys(key, "n", false)
end

return M
