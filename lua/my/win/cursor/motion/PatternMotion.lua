--- @class my.win.cursor.motion.PatternMotion.Position
--- @field compute fun(buf: integer, pattern: string, start: [integer, integer], count:integer, start_kind: "byte_index"|"byte_offset"|nil): [integer, integer]

--- @class my.win.cursor.motion.PatternMotion.Position.Spec
--- @field [-1] my.win.cursor.motion.PatternMotion.Position
--- @field [1] my.win.cursor.motion.PatternMotion.Position

--- @class my.win.cursor.motion.PatternMotion
--- @field name string
--- @field pattern string
--- @field cursor_kind "byte_index"|"byte_offset"|nil
--- @field positions table<string, my.win.cursor.motion.PatternMotion.Position.Spec>
local PatternMotion = {}
PatternMotion.__index = PatternMotion
PatternMotion.positions = {
  ["start"] = {
    [-1] = {
      compute = function(buf, pattern, start, count, start_kind)
        local matches =
          my.buf.search(buf, pattern, start, { count = -(count + 1), strict = false, start_kind = start_kind })
        local match = matches[#matches]
        local first_match = matches[1]
        if not (first_match and first_match.row == start[1] and first_match.col == start[2]) then
          match = #matches == count + 1 and matches[#matches - 1] or match
        end
        return match and { match.row, match.col } or { 1, 0 }
      end,
    },
    [1] = {
      compute = function(buf, pattern, start, count, start_kind)
        local matches = my.buf.search(buf, pattern, start, { count = count, start_kind = start_kind })
        local match = matches[#matches]
        if not match then
          local buf_line_count = vim.api.nvim_buf_line_count(buf)
          local line = vim.api.nvim_buf_get_lines(buf, buf_line_count - 1, buf_line_count, false)[1]
          return { buf_line_count, #line }
        end
        return { match.row, match.col }
      end,
    },
  },
  ["end"] = {
    [-1] = {
      compute = function(buf, pattern, start, count, start_kind)
        if start_kind == "byte_index" then
          local matches = my.buf.search(buf, pattern, start, { count = -count, start_kind = start_kind })
          local match = matches[#matches]
          if not match then
            return { 1, 0 }
          end
          return { match.row, match.end_col - 1 }
        else
          local matches = my.buf.search(buf, pattern, start, { count = -count - 1, start_kind = start_kind })
          local first_match = matches[1]
          local match = matches[#matches]
          if not (first_match and first_match.row == start[1] and first_match.end_col == start[2]) then
            match = #matches == count + 1 and matches[#matches - 1] or match
          end
          if not match then
            return { 1, 0 }
          end
          return { match.row, match.end_col }
        end
      end,
    },
    [1] = {
      compute = function(buf, pattern, start, count, start_kind)
        local matches =
          my.buf.search(buf, pattern, start, { count = count + 1, strict = false, start_kind = start_kind })
        local match = matches[#matches]
        local first_match = matches[1]
        local is_same_end_col = start_kind == "byte_index" and first_match.end_col == start[2] + 1
          or first_match.end_col == start[2]
        if not (first_match and first_match.row == start[1] and is_same_end_col) then
          match = #matches == count + 1 and matches[#matches - 1] or match
        end
        if not match then
          local buf_line_count = vim.api.nvim_buf_line_count(buf)
          local line = vim.api.nvim_buf_get_lines(buf, buf_line_count - 1, buf_line_count, false)[1]
          return { buf_line_count, #line }
        end
        local col = match.end_col
        col = start_kind == "byte_index" and col - 1 or col
        return { match.row, col }
      end,
    },
  },
}

--- @class my.win.cursor.motion.PatternMotion.Config
--- @field name string
--- @field pattern string
--- @field cursor_kind? "byte_offset"|"byte_index"

--- @param config  my.win.cursor.motion.PatternMotion.Config
function PatternMotion:new(config)
  local o = setmetatable({}, self)
  o.pattern = config.pattern
  o.name = config.name
  o.cursor_kind = config.cursor_kind
  return o
end

function PatternMotion:search(buf, start, opts)
  return my.buf.search(buf, self.pattern, start, opts)
end

--- @param specs table<string, my.win.cursor.motion.PatternMotion.Position.Spec>
function PatternMotion.extend_position(specs)
  for name, spec in pairs(specs) do
    PatternMotion.positions[name] = spec
  end
end

--- @class my.win.cursor.motion.PatternMotion.build.Ctx
--- @field motion fun(count: integer, opts: any)
--- @field name string

--- @param callback fun(ctx: my.win.cursor.motion.PatternMotion.build.Ctx)
function PatternMotion:build(callback)
  for name, position in pairs(self.positions) do
    local pattern = self.pattern
    local start_kind = self.cursor_kind
    local motion = function(count, opts)
      vim.validate("count", count, "number")
      vim.validate("opts", opts, "table", true)
      count = math.floor(count)
      if count == 0 then
        return
      end
      opts = opts or {}
      local win = vim.api.nvim_get_current_win()
      local pos = position[count > 0 and 1 or -1] --[[@as my.win.cursor.motion.PatternMotion.Position]]
      count = math.abs(count)
      local buf = vim.api.nvim_win_get_buf(win)
      my.win.cursor.update(win, function(cursor)
        return pos.compute(buf, pattern, cursor, count, start_kind)
      end, true)
    end
    callback({ motion = motion, name = string.format("%s_%s", self.name, name) })
  end
end

return PatternMotion
