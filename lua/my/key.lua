--- @class my.key
local M = {}

local KEYS = {}

local CTRL_I = "<C-i>"
local CTRL_SHIFT_I = "<C-S-i>"
local CTRL_ALT_I = "<C-M-i>"
local CTRL_ALT_SHIFT_I = "<C-M-S-i>"
local CTRL_LEFT_SQUARE_BRACKET = "<C-[>"
local CTRL_SHIFT_LEFT_SQUARE_BRACKET = "<C-S-[>"
local CTRL_ALT_LEFT_SQUARE_BRACKET = "<C-M-[>"
local CTRL_ALT_SHIFT_LEFT_SQUARE_BRACKET = "<C-M-S-[>"
local CTRL_M = "<C-m>"
local CTRL_SHIFT_M = "<C-S-m>"
local CTRL_ALT_M = "<C-M-m>"
local CTRL_ALT_SHIFT_M = "<C-M-S-m>"

local special_keys = {
  [CTRL_I] = "<[Cc]%-[Ii]>",
  ["<Tab>"] = "<[Tt][Aa][Bb]>",
  [CTRL_SHIFT_I] = { "<[Cc]%-[Ss]%-[Ii]>", "<[Ss]%-[Cc]%-[Ii]>" },
  ["<S-Tab>"] = "<[Ss]%-[Tt][Aa][Bb]>",
  [CTRL_ALT_I] = { "<[Cc]%-[Mm]%-[Ii]>", "<[Mm]%-[Cc]%-[Ii]>" },
  ["<M-Tab>"] = "<[Mm]-[Tt][Aa][Bb]>",
  [CTRL_ALT_SHIFT_I] = {
    "<[Cc]%-[Mm]%-[Ss]%-[Ii]>",
    "<[Cc]%-[Ss]%-[Mm]%-[Ii]>",
    "<[Mm]%-[Cc]%-[Ss]%-[Ii]>",
    "<[Mm]%-[Ss]%-[Cc]%-[Ii]>",
    "<[Ss]%-[Cc]%-[Mm]%-[Ii]>",
    "<[Ss]%-[Mm]%-[Cc]%-[Ii]>",
  },
  ["<M-S-Tab>"] = { "<[Mm]%-[Ss]%-[Tt][Aa][Bb]>", "<[Ss]%-[Mm]%-[Tt][Aa][Bb]>" },

  [CTRL_LEFT_SQUARE_BRACKET] = "<[Cc]%-%[>",
  ["<Esc>"] = "<[Ee][Ss][Cc]>",
  [CTRL_SHIFT_LEFT_SQUARE_BRACKET] = { "<[Cc]%-[Ss]%-%[>", "<[Ss]%-[Cc]%-%[>" },
  ["<S-Esc>"] = "<[Ss]%-[Ee][Ss][Cc]>",
  [CTRL_ALT_LEFT_SQUARE_BRACKET] = { "<[Cc]%-[Mm]%-%[>", "<[Mm]%-[Cc]%-%[>" },
  ["<M-Esc>"] = "<[Mm]%-[Ee][Ss][Cc]>",
  [CTRL_ALT_SHIFT_LEFT_SQUARE_BRACKET] = {
    "<[Cc]%-[Mm]%-[Ss]%-%[>",
    "<[Cc]%-[Ss]%-[Mm]%-%[>",
    "<[Mm]%-[Cc]%-[Ss]%-%[>",
    "<[Mm]%-[Ss]%-[Cc]%-%[>",
    "<[Ss]%-[Cc]%-[Mm]%-%[>",
    "<[Ss]%-[Mm]%-[Cc]%-%[>",
  },
  ["<M-S-Esc>"] = { "<[Mm]%-[Ss]%-[Ee][Ss][Cc]>", "<[Ss]%-[Mm]%-[Ee][Ss][Cc]>" },
  [CTRL_M] = "<[Cc]%-[Mm]>",
  ["<CR>"] = "<[Cc][Rr]",
  [CTRL_SHIFT_M] = { "<[Cc]%-[Ss]%-[Mm]>", "<[Ss]%-[Cc]%-[Mm]>" },
  ["<S-CR>"] = "<[Ss]%-[Cc][Rr]>",
  [CTRL_ALT_M] = { "<[Cc]%-[Mm]%-[Mm]>", "<[Mm]%-[Cc]%-[Mm]>" },
  ["<M-CR>"] = "<[Mm]%-[Cc][Rr]>",
  [CTRL_ALT_SHIFT_M] = {
    "<[Cc]%-[Mm]%-[Ss]%-[Mm]>",
    "<[Cc]%-[Ss]%-[Mm]%-[Mm]>",
    "<[Mm]%-[Cc]%-[Ss]%-[Mm]>",
    "<[Mm]%-[Ss]%-[Cc]%-[Mm]>",
    "<[Ss]%-[Cc]%-[Mm]%-[Mm]>",
    "<[Ss]%-[Mm]%-[Cc]%-[Mm]>",
  },
  ["<M-S-CR>"] = { "<[Mm]%-[Ss]%-[Cc][Rr]>", "<[Ss]%-[Mm]%-[Cc][Rr]>" },
}

local maps = {
  ["<C-M-F60>"] = CTRL_I,
  ["<C-M-F59>"] = CTRL_SHIFT_I,
  ["<C-M-F58>"] = CTRL_ALT_I,
  ["<C-M-F57>"] = CTRL_ALT_SHIFT_I,
  ["<C-M-F56>"] = CTRL_LEFT_SQUARE_BRACKET,
  ["<C-M-F55>"] = CTRL_SHIFT_LEFT_SQUARE_BRACKET,
  ["<C-M-F54>"] = CTRL_ALT_LEFT_SQUARE_BRACKET,
  ["<C-M-F53>"] = CTRL_ALT_SHIFT_LEFT_SQUARE_BRACKET,
  ["<C-M-F52>"] = CTRL_M,
  ["<C-M-F51>"] = CTRL_SHIFT_M,
  ["<C-M-F50>"] = CTRL_ALT_M,
  ["<C-M-F49>"] = CTRL_ALT_SHIFT_M,
  ["<M-C-F60>"] = CTRL_I,
  ["<M-C-F59>"] = CTRL_SHIFT_I,
  ["<M-C-F58>"] = CTRL_ALT_I,
  ["<M-C-F57>"] = CTRL_ALT_SHIFT_I,
  ["<M-C-F56>"] = CTRL_LEFT_SQUARE_BRACKET,
  ["<M-C-F55>"] = CTRL_SHIFT_LEFT_SQUARE_BRACKET,
  ["<M-C-F54>"] = CTRL_ALT_LEFT_SQUARE_BRACKET,
  ["<M-C-F53>"] = CTRL_ALT_SHIFT_LEFT_SQUARE_BRACKET,
  ["<M-C-F52>"] = CTRL_M,
  ["<M-C-F51>"] = CTRL_SHIFT_M,
  ["<M-C-F50>"] = CTRL_ALT_M,
  ["<M-C-F49>"] = CTRL_ALT_SHIFT_M,
}

--- @param key string
--- @return string|nil
local function normalize_special_key(key)
  for k, pattern in pairs(special_keys) do
    if type(pattern) ~= "table" then
      pattern = { pattern }
    end
    for _, p in ipairs(pattern) do
      if key:match(p) then
        return k
      end
    end
  end
end

--- @param key string
--- @return string
local function normalize_key(key)
  return normalize_special_key(key) or vim.fn.keytrans(vim.keycode(key))
end

--- @param key string
--- @return string
local function to_term_key(key)
  return KEYS[normalize_key(key)] or key
end

--- @param key string
--- @return string
local function from_term_key(key)
  for lhs, rhs in pairs(KEYS) do
    if rhs == key then
      key = lhs
      break
    end
  end
  return key
end

--- @param key_sequence string
--- @return string
local function normalize_keys(key_sequence)
  for lhs, rhs in pairs(maps) do
    local pattern = special_keys[rhs]
    if type(pattern) == "string" then
      pattern = { pattern }
    end
    for _, p in ipairs(pattern) do
      key_sequence = key_sequence:gsub(p, lhs)
    end
  end
  return key_sequence
end

--- @param keys string
--- @param trans fun(key: string): string
--- @return string
local function trans_keys_strict(keys, trans)
  keys = normalize_keys(keys)
  local _, chords = vim.keycode(keys, true)
  local new_keys = ""
  for _, chord in ipairs(chords or {}) do
    local key = chord.keys
    if maps[key] then
      key = maps[key]
    end
    new_keys = new_keys .. trans(key)
  end
  return new_keys
end

--- @param keys string
--- @param trans fun(key: string): string
--- @return string
local function trans_keys(keys, trans)
  local _, chords = vim.keycode(keys, true)
  local new_keys = ""
  for _, chord in ipairs(chords or {}) do
    if special_keys[chord.keys] then
      return trans_keys_strict(keys, trans)
    end
    new_keys = new_keys .. trans(chord.keys)
  end
  return new_keys
end

---  @param lhs string
---  @param rhs string
function M.set(lhs, rhs)
  vim.validate("lhs", lhs, "string")
  vim.validate("rhs", rhs, "string")
  KEYS[normalize_key(lhs)] = normalize_key(rhs)
end

--- @param lhs string
function M.del(lhs)
  vim.validate("lhs", lhs, "string")
  KEYS[normalize_key(lhs)] = nil
end

--- @param keys string
--- @return string
function M.to_term(keys)
  vim.validate("key", keys, "string")
  return trans_keys(keys, to_term_key)
end

--- @param keys string
--- @return string
function M.from_term(keys)
  vim.validate("key", keys, "string")
  return trans_keys(keys, from_term_key)
end

return M
