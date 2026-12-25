--- @class my.insert.VISUAL
local M = {}

--- @class my.insert.VISUAL.LineInsert.Opts

--- @param count integer Insert count
--- @param opts? my.insert.VISUAL.LineInsert.Opts
function M.line_start(count, opts)
  vim.validate("count", count, "number")
  vim.validate("opts", opts, "table", true)
  count = math.floor(count)
  assert(count > 0, "my.insert.VISUAL.line_start(): insert count must > 0")
  opts = opts or {}
  local mode = vim.api.nvim_get_mode().mode
  if mode == "v" then
    vim.cmd("normal! v")
    local start_row, start_col = unpack(vim.api.nvim_buf_get_mark(0, "<"))
    vim.api.nvim_win_set_cursor(0, { start_row, start_col })
    vim.api.nvim_feedkeys(count .. "i", "nt", false)
  elseif mode == "V" then
  elseif mode == "" then
    if not my.buf.mcursor.exist() then
      vim.cmd("normal! ")
      local start_pos = vim.fn.getpos("'<")
      local end_pos = vim.fn.getpos("'>")
      local topline = math.min(start_pos[2], end_pos[2])
      local botline = math.max(start_pos[2], end_pos[2])
      local leftcol = math.min(start_pos[3], end_pos[3])
      local left_vcol = math.min(vim.fn.virtcol("'<") --[[@as integer]], vim.fn.virtcol("'>") --[[@as integer]])

      local virtualedit = vim.wo.virtualedit
      vim.wo.virtualedit = "onemore"
      for i = topline, botline do
        local col = vim.fn.virtcol2col(0, i, left_vcol) - 1
        if i == botline then
          pcall(vim.api.nvim_win_set_cursor, 0, { i, col })
        else
          local line = vim.api.nvim_buf_get_lines(0, i - 1, i, false)[1]
          if leftcol > #line then
            col = col + 1
          end
          pcall(vim.api.nvim_buf_set_extmark, 0, my.multicursor.ns, i - 1, col, {})
        end
      end
      vim.wo.virtualedit = virtualedit

      vim.api.nvim_create_autocmd("CmdAtom", {
        callback = function(ev)
          if ev.data.type == "insert" then
            vim.api.nvim_buf_clear_namespace(0, my.buf.mcursor.ns, 0, -1)
            return true
          end
        end,
      })
      vim.api.nvim_feedkeys(count .. "i", "nt", false)
    else
      vim.api.nvim_feedkeys(count .. "I", "nt", false)
    end
  end
end

--- @param count integer Insert count
--- @param opts? my.insert.VISUAL.LineInsert.Opts
function M.line_end(count, opts)
  vim.validate("count", count, "number")
  vim.validate("opts", opts, "table", true)
  count = math.floor(count)
  assert(count > 0, "my.insert.VISUAL.line_start(): insert count must > 0")
  opts = opts or {}
  local mode = vim.api.nvim_get_mode().mode
  if mode == "v" then
    vim.cmd("normal! v")
    local row, col = unpack(vim.api.nvim_buf_get_mark(0, ">"))
    vim.api.nvim_win_set_cursor(0, { row, col })
    vim.api.nvim_feedkeys(count .. "a", "nt", false)
  elseif mode == "V" then
  elseif mode == "" then
    if not my.buf.mcursor.exist() then
      vim.cmd("normal! ")
      local start_pos = vim.fn.getpos("'<")
      local end_pos = vim.fn.getpos("'>")
      local top = math.min(start_pos[2], end_pos[2])
      local bottom = math.max(start_pos[2], end_pos[2])
      local right = math.max(vim.fn.virtcol("'<") --[[@as integer]], vim.fn.virtcol("'>") --[[@as integer]])

      for i = top, bottom do
        local col = vim.fn.virtcol2col(0, i, right) - 1
        if i == bottom then
          vim.api.nvim_win_set_cursor(0, { i, col })
        else
          local line = vim.api.nvim_buf_get_lines(0, i - 1, i, false)[1]
          if col <= #line then
            vim.api.nvim_buf_set_extmark(0, my.multicursor.ns, i - 1, col, {})
          end
        end
      end
      vim.api.nvim_create_autocmd("CmdAtom", {
        callback = function(ev)
          if ev.data.type == "insert" then
            vim.api.nvim_buf_clear_namespace(0, my.buf.mcursor.ns, 0, -1)
            return true
          end
        end,
      })
      vim.api.nvim_feedkeys(count .. "a", "n", false)
    end
  else
    vim.api.nvim_feedkeys(count .. "A", "nt", false)
  end
end

--- @param count integer
function M.non_blank_line_start(count)
  vim.validate("count", count, "number")
end

--- @param count integer
function M.non_blank_line_end(count)
  vim.validate("count", count, "number")
end

--- @param count integer
function M.word_start(count)
  vim.validate("count", count, "number")
end

--- @param count integer
function M.word_end(count)
  vim.validate("count", count, "number")
end

--- @param count integer
function M.WORD_start(count)
  vim.validate("count", count, "number")
end

--- @param count integer
function M.WORD_end(count)
  vim.validate("count", count, "number")
end

return M
