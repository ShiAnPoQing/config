--- @class my.mode
local M = my.module.defer_require("my.mode", {
  NORMAL = true,
  ["n"] = "NORMAL",
  VISUAL = true,
  ["x"] = "VISUAL",
  SELECT = true,
  ["s"] = "SELECT",
  COMMAND = true,
  ["c"] = "COMMAND",
  OPERATOR = true,
  ["o"] = "OPERATOR",
  INSERT = true,
  ["i"] = "INSERT",
})

--- @class my.mode.create.Opts
--- @field mode string mode
--- @field pmode string parent mode
--- @field leader string
--- @field on_start? fun(ctx: table)
--- @field on_stop? fun(ctx: table)

--- @class my.mode.Config: my.mode.create.Opts

--- @type table<string, my.mode.Config>
local modes = {}

--- @param config my.mode.create.Opts
function M.create(config)
  vim.validate("config", config, "table")
  vim.validate("config.mode", config.mode, "string")
  vim.validate("config.pmode", config.pmode, "string")
  vim.validate("config.key", config.leader, "string")
  config = vim.deepcopy(config)
  if modes[config.mode] then
    error(string.format('my.mode.create(): Mode "%s" already exists', config.mode))
    return
  end
  modes[config.mode] = config --[[@as my.mode.Config]]
end

--- @param mode string
--- @return my.mode.Config
function M.get_info(mode)
  return vim.deepcopy(modes[mode])
end

--- @param mode string
--- @param ctx any
function M.start(mode, ctx)
  vim.validate("mode", mode, "string")
  local cfg = modes[mode]
  if not cfg then
    error(string.format('my.mode.enter(): Mode "%s" is undefined', mode))
    return
  end
  local nvim_mode = vim.api.nvim_get_mode().mode
  if nvim_mode ~= cfg.pmode then
    error(string.format('my.mode.enter(): Must be in mode "%s" to enter mode "%s"', cfg.pmode, mode))
    return
  end
  my.var.set("mode", mode)
  my.util.try(cfg.on_start, ctx)
  vim.api.nvim_feedkeys(vim.keycode(cfg.leader), "mit", false)
end

--- @param mode string
function M.stop(mode, ctx)
  vim.validate("mode", mode, "string")
  local cfg = modes[mode]
  if not cfg then
    error(string.format('my.mode.enter(): Mode "%s" is undefined', mode))
    return
  end
  my.util.try(cfg.on_stop, ctx)
  my.var.set("mode", nil)
end

return M
