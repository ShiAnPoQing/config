--- @class my.util
local M = vim._defer_require("my.util", {})

function M.try(fn, ...)
  if type(fn) == "function" then
    return fn(...)
  end
end

function M.get_mode()
  return vim.api.nvim_get_mode().mode
end

--- @param root string
--- @param mod table<string, boolean|string|fun(t: table): any>
function M.defer_require(root, mod)
  return setmetatable({ _submodules = mod }, {
    ---@param t table<string, any>
    ---@param k string
    __index = function(t, k)
      if not mod[k] then
        return
      end

      if type(mod[k]) == "function" then
        t[k] = mod[k](t)
        return t[k]
      end

      -- alias
      if type(mod[k]) == "string" then
        ---@diagnostic disable-next-line: cast-local-type
        k = mod[k]
      end

      local name = string.format("%s.%s", root, k)
      t[k] = require(name)
      return t[k]
    end,
  })
end

--- @return '"'|'*'|'+'
function M.get_yank_default_regname()
  local clipboard = vim.opt.clipboard:get()
  if #clipboard == 0 then
    return '"'
  end
  if #clipboard == 1 and clipboard[1] == "unnamed" then
    return "*"
  end
  return "+"
end

--- @param str string
--- @param byte_idx integer
--- @return string
function M.str_char_at(str, byte_idx)
  vim.validate("str", str, "string")
  vim.validate("byte_idx", byte_idx, "number")
  local ok1, start_off = pcall(vim.str_utf_start, str, byte_idx)
  if not ok1 then
    return ""
  end
  local ok2, end_off = pcall(vim.str_utf_end, str, byte_idx)
  if not ok2 then
    return ""
  end
  return str:sub(byte_idx + start_off, byte_idx + end_off)
end

--- @param str string
--- @return string
function M.str_char_reverse(str)
  local chars = vim.fn.strchars(str)
  local result = {}
  for i = chars, 1, -1 do
    -- strcharpart 的 start 索引从 0 开始
    table.insert(result, vim.fn.strcharpart(str, i - 1, 1))
  end
  return table.concat(result)
end

--- @param fn fun(...)
--- @return any
function M.output_call(fn, ...)
  local params = { ... }
  vim.api.nvim_create_user_command("MYOUTPUT", function()
    fn(unpack(params))
  end)
  local output = vim.api.nvim_exec2("MYOUTPUT", { output = true }).output
  vim.api.nvim_del_user_command("MYOUTPUT")
  return output
end

return M
