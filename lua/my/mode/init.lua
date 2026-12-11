--- @class my.mode
local M = {}

--- @class my.mode.create.Opts
--- @field mode string mode
--- @field pmode string parent mode
--- @field key string
--- @field enter? fun(ctx: table)
--- @field leave? fun(ctx: table)

--- @class my.mode.Config: my.mode.create.Opts

--- @type table<string, my.mode.Config>
local modes = {}

--- @param config my.mode.create.Opts
function M.create(config)
  vim.validate("config", config, "table")
  vim.validate("config.mode", config.mode, "string")
  vim.validate("config.pmode", config.pmode, "string")
  vim.validate("config.key", config.key, "string")
  if modes[config.mode] then
    error(string.format('my.mode.create(): Mode "%s" already exists', config.mode))
    return
  end
  modes[config.mode] = config --[[@as my.mode.Config]]
end

--- @param mode string
--- @return my.mode.Config
function M.get(mode)
  return modes[mode]
end

--- @param mode string
--- @param ctx any
function M.enter(mode, ctx)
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
  if type(cfg.enter) == "function" then
    cfg.enter(ctx)
  end
  vim.api.nvim_feedkeys(vim.keycode(cfg.key), "mit", false)
end

function M.leave(mode, ctx)
  vim.validate("mode", mode, "string")
  local cfg = modes[mode]
  if not cfg then
    error(string.format('my.mode.enter(): Mode "%s" is undefined', mode))
    return
  end
  if type(cfg.leave) == "function" then
    cfg.leave(ctx)
  end
  my.var.set("mode", nil)
end

return M
