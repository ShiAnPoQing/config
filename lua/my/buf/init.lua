local submodules = {
  mcursor = {
    scope = true,
  },
}

--- @class my.buf
--- @field mcursor my.buf.mcursor
--- @field [integer] my.buf
local M = { _submodules = submodules }

setmetatable(M, {
  __index = function(t, k)
    if type(k) == "number" then
      local buf = k
      if not vim.api.nvim_buf_is_valid(buf) then
        vim.notify(string.format("my.buf[%d]: Invalid buf", buf), vim.log.levels.ERROR)
        return nil
      end
      vim.api.nvim_create_autocmd({ "BufDelete", "BufWipeout" }, {
        callback = function()
          t[k] = nil
          return true
        end,
        buf = buf,
      })
      t[k] = my.module.wrap_callable(function(callback)
        return vim.api.nvim_buf_call(buf, callback)
      end, M)
      return t[k]
    end
    if not submodules[k] then
      return
    end
    local name = string.format("%s.%s", "my.buf", k)
    t[k] = require(name)
    return t[k]
  end,
})

do
  --- @param buf integer
  --- @param start integer
  --- @param end_ integer
  --- @param trim_trail boolean
  --- @param trim_lead boolean
  local function compute_new_cursor(buf, start, end_, trim_trail, trim_lead)
    local cur_buf = vim.api.nvim_get_current_buf()
    if buf ~= 0 and cur_buf ~= buf then
      return
    end
    local buf_line_count = vim.api.nvim_buf_line_count(buf)
    local _start = start < 0 and buf_line_count + 1 + start or start
    local _end = end_ < 0 and buf_line_count + 1 + end_ or end_
    local cursor = vim.api.nvim_win_get_cursor(0)
    if not (_start + 1 <= cursor[1] and _end + 1 > cursor[1]) then
      return
    end
    local cur_line = vim.api.nvim_get_current_line()
    if trim_trail then
      local col = cur_line:reverse():find("%S") or 0
      col = #cur_line - col
      cursor[2] = math.min(cursor[2], col)
    end
    if trim_lead then
      local col = cur_line:find("%S") or #cur_line + 1
      col = col - 1
      cursor[2] = math.max(cursor[2] - col, 0)
    end
    return cursor
  end
  --- @class my.buf.trim_lines.Opts
  --- @field mode? "lead"|"trail"|("lead"|"trail")[] default { "lead", "trail" }

  --- @param start integer
  --- @param end_ integer
  --- @param opts? my.buf.trim_lines.Opts
  function M.trim_lines(start, end_, opts)
    vim.validate("start", start, "number")
    vim.validate("end_", end_, "number")
    vim.validate("opts", opts, "table", true)
    opts = opts or {}
    local buf = vim.api.nvim_get_current_buf()
    if not vim.api.nvim_buf_is_valid(buf) then
      vim.notify(string.format("my.buf[%d]: Buffer %d doest not exist", buf, buf), vim.log.levels.ERROR)
      return
    end
    start = math.floor(start)
    end_ = math.floor(end_)
    vim.validate("opts.mode", opts.mode, { "string", "table" }, true)
    local mode = opts.mode or { "lead", "trail" }
    if type(mode) == "string" then
      mode = { mode }
    end
    local trim_lead = vim.list_contains(mode, "lead")
    local trim_trail = vim.list_contains(mode, "trail")
    local lines = vim.api.nvim_buf_get_lines(buf, start, end_, false)
    local cursor = compute_new_cursor(buf, start, end_, trim_trail, trim_lead)
    local new_lines = {}
    for _, line in ipairs(lines) do
      local new_line
      if trim_lead and trim_trail then
        new_line = vim.trim(line)
      elseif trim_lead then
        new_line = vim.fn.trim(line, "", 1)
      elseif trim_trail then
        new_line = vim.fn.trim(line, "", 2)
      end
      new_lines[#new_lines + 1] = new_line
    end
    vim.api.nvim_buf_set_lines(buf, start, end_, false, new_lines)
    if cursor then
      vim.api.nvim_win_set_cursor(0, cursor)
    end
  end
end

do
  --- @param limit any
  --- @return integer|nil
  local function normalize_limit(limit)
    if not limit then
      return
    end
    if type(limit) ~= "number" then
      error(string.format('my.buf.search(): "%s" expected number, but got type %s', limit, type(limit)))
    end
    return math.floor(limit)
  end

  --- @param buf integer
  --- @param start integer|[integer, integer]
  --- @param finish integer|[integer, integer]|nil
  --- @param backward boolean
  --- @return integer, integer, integer, integer
  local function normalize_range(buf, start, finish, backward)
    --- @type [integer, integer], [integer, integer]
    local new_start, new_finish
    if backward then
      finish = finish or { 1, 0 }
      -- stylua: ignore
      ---@diagnostic disable-next-line: param-type-mismatch
      new_finish = type(start) == "table" and start or { start, #vim.api.nvim_buf_get_lines(buf, start - 1, start, false)[1] }
      new_start = type(finish) == "table" and finish or { finish, 0 }
    else
      finish = finish or vim.api.nvim_buf_line_count(buf)
      new_start = type(start) == "table" and start or { start, 0 }
      -- stylua: ignore
      ---@diagnostic disable-next-line: param-type-mismatch
      new_finish = type(finish) == 'table' and finish or { finish, #vim.api.nvim_buf_get_lines(buf, finish - 1, finish, false)[1] }
    end
    return math.floor(new_start[1]), math.floor(new_start[2]), math.floor(new_finish[1]), math.floor(new_finish[2])
  end

  --- @class my.buf.search.Opts
  --- @field kind? "char"|"byte" default "byte"
  --- @field strict? boolean default true
  --- @field finish? integer|[integer, integer]
  --- @field limit? integer default nil
  --- @field backward? boolean

  --- @class my.buf.search.Result
  --- @field start_row integer
  --- @field start_col integer
  --- @field end_row integer
  --- @field end_col integer
  --- @field text string

  --- @class my.buf.search._Opts
  --- @field start_row integer
  --- @field start_col integer
  --- @field end_row integer
  --- @field end_col integer
  --- @field limit integer|nil
  --- @field backward boolean
  --- @field strict boolean
  --- @field kind "char"|"byte"

  --- @param buf integer
  --- @param start integer|[integer, integer]
  --- @param opts my.buf.search.Opts
  --- @return my.buf.search._Opts
  local function normalize_search_opts(buf, start, opts)
    local limit = normalize_limit(opts.limit)
    local backward = opts.backward == true
    local strict = opts.strict ~= false
    local kind = opts.kind == "char" and opts.kind or "byte"
    local start_row, start_col, end_row, end_col = normalize_range(buf, start, opts.finish, backward)

    return {
      strict = strict,
      start_row = start_row,
      start_col = start_col,
      end_row = end_row,
      end_col = end_col,
      limit = limit,
      kind = kind,
      backward = backward,
    }
  end

  --- @param buf integer
  --- @param pattern string,
  --- @param opts my.buf.search._Opts
  --- @return my.buf.search.Result[]
  local function search(buf, pattern, opts)
    buf = buf == 0 and vim.api.nvim_get_current_buf() or buf
    local start_row, start_col, end_row, end_col = opts.start_row, opts.start_col, opts.end_row, opts.end_col

    local limit = opts.limit
    local strict = opts.strict
    local backward = opts.backward

    if opts.kind == "char" then
      if strict then
        local line = vim.api.nvim_buf_get_lines(buf, start_row - 1, start_row, false)[1]
        local start_char = vim.fn.strpart(line, start_col, 1, 1)
        start_col = start_col + #start_char
      else
        local line = vim.api.nvim_buf_get_lines(buf, end_row - 1, end_row, false)[1]
        local end_char = vim.fn.strpart(line, end_col, 1, 1)
        end_col = end_col + #end_char
      end
    end

    --- @type  my.buf.search.Result[]
    local matches = {}

    local function should_match(line, item)
      local match_start_col = item.byteidx
      local match_end_col = match_start_col + #item.text

      return (
        (
          line == start_row
          and ((strict and match_start_col >= start_col) or (not strict and match_end_col > start_col))
        ) or line ~= start_row
      )
        and (
          (line == end_row and ((strict and match_end_col <= end_col) or (not strict and match_start_col < end_col)))
          or line ~= end_row
        )
    end

    --- @param lnum integer
    --- @param end_ integer
    --- @param step integer
    local function match(lnum, end_, step)
      if (step > 0 and lnum > end_) or (step < 0 and lnum < end_) then
        return
      end

      --- @type any[]
      local list = vim.fn.matchbufline(buf, pattern, lnum, lnum)
      if step < 0 then
        --- @diagnostic disable-next-line: undefined-field
        list = vim.iter(list):rev():totable()
      end
      for _, item in ipairs(list) do
        if should_match(lnum, item) then
          matches[#matches + 1] = {
            start_row = lnum,
            start_col = item.byteidx,
            end_row = lnum,
            end_col = item.byteidx + #item.text,
            text = item.text,
          }
        end
        if limit and #matches == limit then
          return
        end
      end
      match(lnum + step, end_, step)
    end

    if backward then
      match(end_row, start_row, -1)
    else
      match(start_row, end_row, 1)
    end

    return matches
  end

  --- @param pattern string
  --- @param start integer|[integer, integer]
  --- @param opts? my.buf.search.Opts
  --- @return my.buf.search.Result[]
  function M.search(pattern, start, opts)
    vim.validate("pattern", pattern, "string")
    vim.validate("start", start, { "number", "table" })
    vim.validate("opts", opts, "table", true)
    opts = opts or {}
    local buf = vim.api.nvim_get_current_buf()
    return search(buf, pattern, normalize_search_opts(buf, start, opts))
  end

  --- @param charclass string
  --- @param start integer|[integer, integer]
  --- @param opts? table
  function M.search_charclass(charclass, start, opts)
    vim.validate("charclass", charclass, "string")
    vim.validate("start", start, "table")
    vim.validate("opts", opts, "table", true)
    opts = opts or {}
  end

  --- @class my.buf.search_position.Opts: my.buf.search.Opts
  --- @field offset? fun(result: my.buf.search.Result): integer default 0

  --- @param pattern string
  --- @param start integer|[integer, integer]
  --- @param opts? my.buf.search_position.Opts
  --- @return [integer, integer]|nil
  function M.search_position(pattern, start, opts)
    vim.validate("pattern", pattern, "string")
    vim.validate("start", start, { "number", "table" })
    vim.validate("opts", opts, "table", true)
    opts = opts or {}
    local buf = vim.api.nvim_get_current_buf()
    local _opts = normalize_search_opts(buf, start, opts)
    local strict = _opts.strict
    local backward = _opts.backward
    local get_offset = type(opts.offset) == "function" and opts.offset or function()
      return 0
    end
    --- @param result my.buf.search.Result
    --- @return integer
    local function compute_col(result)
      local offset = get_offset(result)
      offset = type(offset) == "number" and math.floor(offset) or 0
      offset = math.max(0, offset)
      return result.start_col + #vim.fn.strcharpart(result.text, 0, offset)
    end

    if strict then
      local results = search(buf, pattern, _opts)
      local last = results[#results]
      if not last then
        return
      end
      return { last.end_row, compute_col(last) }
    end

    local limit = _opts.limit and _opts.limit + 1
    _opts.limit = limit
    local results = search(buf, pattern, _opts)
    local last = results[#results]
    if not last then
      return
    end
    if limit and #results == limit then
      local first_match = results[1]
      local col = compute_col(first_match)
      if (not backward and col > _opts.start_col) or (backward and col < _opts.end_col) then
        last = results[#results - 1]
      end
    end
    return { last.start_row, compute_col(last) }
  end

  --- @param start integer|[integer, integer]
  --- @param opts? my.buf.search.Opts
  --- @return my.buf.search.Result[]
  function M.search_word(start, opts)
    return my.buf.search([[\(\%(\%(\k\)\@!\S\)\+\)\|\(\k\+\)]], start, opts)
  end

  local function utf8_reverse_nvim(s)
    local chars = vim.fn.strchars(s)
    local result = {}
    for i = chars, 1, -1 do
      -- strcharpart 的 start 索引从 0 开始
      table.insert(result, vim.fn.strcharpart(s, i - 1, 1))
    end
    return table.concat(result)
  end

  --- @param buf integer
  --- @param start_row integer
  --- @param end_row integer
  --- @param is_done fun(ctx: my.buf.search.Result): boolean|nil
  --- @param backword boolean|nil
  local function match_word(buf, start_row, end_row, is_done, backword)
    backword = backword == true
    for i = backword and end_row or start_row, backword and start_row or end_row, backword and -1 or 1 do
      local line = vim.api.nvim_buf_get_lines(buf, i - 1, i, false)[1]
      if backword then
        line = utf8_reverse_nvim(line)
      end
      local ccol = 0
      local scls
      local scol
      local text = ""
      for _, pos in ipairs(vim.str_utf_pos(line)) do
        ccol = pos - 1
        local char = vim.fn.strpart(line:sub(pos), 0, 1, 1)
        local cls = vim.fn.charclass(char)
        if cls == scls then
          text = backword and char .. text or text .. char
        else
          if scls ~= nil and scls ~= 0 then
            local done = is_done({
              start_row = i,
              start_col = backword and #line - ccol or scol,
              end_row = i,
              end_col = backword and #line - scol or ccol,
              text = text,
            })
            if done then
              return
            end
          end
          scls = cls
          scol = ccol
          text = char
        end
      end
      if #line > 0 then
        ccol = #line

        local done = is_done({
          start_row = i,
          start_col = backword and #line - ccol or scol,
          end_row = i,
          end_col = backword and #line - scol or ccol,
          text = text,
        })

        if done then
          return
        end
      end
    end
  end

  --- @param buf integer
  --- @param opts my.buf.search._Opts
  --- @return my.buf.search.Result[]
  local function search_word(buf, opts)
    buf = buf == 0 and vim.api.nvim_get_current_buf() or buf
    local start_row, start_col, end_row, end_col = opts.start_row, opts.start_col, opts.end_row, opts.end_col

    local limit = opts.limit
    local strict = opts.strict
    local backward = opts.backward

    if opts.kind == "char" then
      if strict then
        local line = vim.api.nvim_buf_get_lines(buf, start_row - 1, start_row, false)[1]
        local start_char = vim.fn.strpart(line, start_col, 1, 1)
        start_col = start_col + #start_char
      else
        local line = vim.api.nvim_buf_get_lines(buf, end_row - 1, end_row, false)[1]
        local end_char = vim.fn.strpart(line, end_col, 1, 1)
        end_col = end_col + #end_char
      end
    end

    --- @param result my.buf.search.Result
    local function should_match(result)
      local line = result.start_row
      local match_start_col = result.start_col
      local match_end_col = result.end_col
      return (
        (
          line == start_row
          and ((strict and match_start_col >= start_col) or (not strict and match_end_col > start_col))
        ) or line ~= start_row
      )
        and (
          (line == end_row and ((strict and match_end_col <= end_col) or (not strict and match_start_col < end_col)))
          or line ~= end_row
        )
    end

    local results = {}

    match_word(buf, start_row, end_row, function(result)
      if should_match(result) then
        table.insert(results, result)
      end
      if limit and #results == limit then
        return true
      end
    end, backward)

    return results
  end

  --- @param start integer|[integer, integer]
  --- @param opts? my.buf.search.Opts
  --- @return my.buf.search.Result[]
  function M._search_word(start, opts)
    vim.validate("start", start, { "number", "table" })
    vim.validate("opts", opts, "table", true)
    opts = opts or {}
    local buf = vim.api.nvim_get_current_buf()
    return search_word(buf, normalize_search_opts(buf, start, opts))
  end

  --- @param start integer|[integer, integer]
  --- @param opts? my.buf.search_position.Opts
  --- @return [integer, integer]|nil
  function M._search_word_position(start, opts)
    vim.validate("start", start, { "number", "table" })
    vim.validate("opts", opts, "table", true)
    opts = opts or {}
    local buf = vim.api.nvim_get_current_buf()
    local _opts = normalize_search_opts(buf, start, opts)
    local strict = _opts.strict
    local backward = _opts.backward
    local get_offset = type(opts.offset) == "function" and opts.offset or function()
      return 0
    end
    --- @param result my.buf.search.Result
    --- @return integer
    local function compute_col(result)
      local offset = get_offset(result)
      offset = type(offset) == "number" and math.floor(offset) or 0
      offset = math.max(0, offset)
      return result.start_col + #vim.fn.strcharpart(result.text, 0, offset)
    end

    if strict then
      local results = search_word(buf, _opts)
      local last = results[#results]
      if not last then
        return
      end
      return { last.end_row, compute_col(last) }
    end

    local limit = _opts.limit and _opts.limit + 1
    _opts.limit = limit
    local results = search_word(buf, _opts)
    local last = results[#results]
    if not last then
      return
    end
    if limit and #results == limit then
      local first_match = results[1]
      local col = compute_col(first_match)
      if
        (
          not backward
          and (
            (_opts.start_row == first_match.start_row and col > _opts.start_col)
            or _opts.start_row < first_match.start_row
          )
        )
        or (
          backward
          and (
            (_opts.end_row == first_match.start_row and col < _opts.end_col)
            or _opts.end_row > first_match.start_row
          )
        )
      then
        last = results[#results - 1]
      end
    end
    return { last.start_row, compute_col(last) }
  end

  --- @param start integer|[integer, integer]
  --- @param opts? my.buf.search.Opts
  --- @return my.buf.search.Result[]
  function M.search_WORD(start, opts)
    return my.buf.search([[\S\+]], start, opts)
  end

  --- @param start integer|[integer, integer]
  --- @param opts? my.buf.search_position.Opts
  --- @return [integer, integer]|nil
  function M.search_word_position(start, opts)
    return my.buf.search_position([[\(\%(\%(\k\)\@!\S\)\+\)\|\(\k\+\)]], start, opts)
  end

  --- @param start integer|[integer, integer]
  --- @param opts? my.buf.search_position.Opts
  --- @return [integer, integer]|nil
  function M.search_WORD_position(start, opts)
    return my.buf.search_position([[\S\+]], start, opts)
  end
end

do
  local function notify_error(formatstr, ...)
    vim.notify(string.format("my.buf.list: " .. formatstr, ...), vim.log.levels.ERROR)
  end

  local function normalize_filter(filter)
    if not filter then
      return
    end

    if type(filter) == "function" then
      return { filter = filter, pattern = {} }
    end

    if type(filter.mode) ~= "string" then
      notify_error('"filter.mode" expected one of "filetype"|"glob"|"regex", but got type %s', type(filter.mode))
      return
    end

    if not vim.list_contains({ "filetype", "glob", "regex" }, filter.mode) then
      notify_error('"filter.mode" expected one of "filetype"|"glob"|"regex", but got %s', filter.mode)
      return
    end

    local pattern = filter.pattern
    local pattern_type = type(pattern)
    if pattern_type == "table" then
    elseif type(pattern_type) == "string" then
      filter.pattern = { pattern }
    else
      notify_error('"filter.pattern" expected string|string[], but got type %s', type(pattern))
      return
    end

    local filter_func = filter.filter
    if filter_func and type(filter_func) ~= "function" then
      notify_error('"filter.filter" expected function, but got type %s', type(filter_func))
      return
    end

    return filter
  end

  local function get_filter_func(filter)
    if not filter then
      return function()
        return true
      end
    end
    local filterfunc

    local mode = filter.mode
    local patterns = filter.pattern
    if mode == "filetype" then
      filterfunc = function(buf, name)
        local ft = vim.api.nvim_get_option_value("filetype", { buf = buf, scope = "local" })
        if not vim.list_contains(patterns, ft) then
          return false
        end
        if not filter.filter then
          return true
        end
        return filter.filter({ buf = buf, name = name, filetype = ft, mode = mode, pattern = patterns })
      end
    elseif mode == "glob" then
      local lpegs = {}
      for _, pattern in ipairs(patterns) do
        lpegs[#lpegs + 1] = vim.glob.to_lpeg(pattern)
      end
      filterfunc = function(buf, name)
        local short_name = vim.fn.fnamemodify(name, ":t")
        for _, lpeg in ipairs(lpegs) do
          if lpeg:match(short_name) then
            if not filter.filter then
              return true
            end
            return filter.filter({ buf = buf, name = name, mode = mode, pattern = patterns })
          end
        end
        return false
      end
    elseif mode == "regex" then
      local regexs = {}
      for _, pattern in ipairs(patterns) do
        regexs[#regexs + 1] = vim.regex(pattern)
      end
      filterfunc = function(buf, name)
        for _, regex in ipairs(regexs) do
          if not vim.startswith(name, "term://") and regex:match_str(name) then
            if not filter.filter then
              return true
            end
            return filter.filter({ buf = buf, name = name, mode = mode, pattern = patterns })
          end
        end
        return false
      end
    elseif not mode then
      filterfunc = function(buf, name)
        return filter.filter({ buf = buf, name = name })
      end
    end
    return filterfunc
  end

  local function get_buf_items(opts)
    local filterfunc = get_filter_func(normalize_filter(opts.filter))
    local listed = opts.listed ~= false
    local items = {}
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      local name = vim.api.nvim_buf_get_name(buf)
      local buflisted = vim.api.nvim_get_option_value("buflisted", { scope = "local", buf = buf })
      if listed and not buflisted then
        goto next
      end
      local filter = filterfunc(buf, name)
      if filter then
        table.insert(items, {
          buf = buf,
          name = name,
        })
      end
      ::next::
    end
    return items
  end

  local function format_items(items)
    local new_items = {}
    for _, item in ipairs(items) do
      local a = vim.api.nvim_buf_get_mark(item.buf, '"')[1]
      new_items[#new_items + 1] =
        string.format('  %d   "%s"  line %d', item.buf, vim.fn.fnamemodify(item.name, ":~:."), a)
    end
    return new_items
  end

  --- @alias my.buf.list.Opts.Filter.Mode "filetype"|"glob"|"regex"

  --- @class my.buf.list.Opts.FilterContext
  --- @field buf integer
  --- @field name string

  --- @class my.buf.list.Opts.Filter.FilterContext: my.buf.list.Opts.FilterContext
  --- @field pattern string[]
  --- @field mode my.buf.list.Opts.Filter.Mode
  --- @field filetype? string

  --- @class my.buf.list.Opts.Filter
  --- @field pattern? string|string[]
  --- @field mode my.buf.list.Opts.Filter.Mode
  --- @field filter? fun(ctx: my.buf.list.Opts.Filter.FilterContext): boolean|nil

  --- @class my.buf.list.Opts
  --- @field filter? my.buf.list.Opts.Filter|fun(ctx: my.buf.list.Opts.FilterContext): boolean|nil
  --- @field listed? boolean

  --- @param opts? my.buf.list.Opts Optional parameters:
  --- - filter?: `my.buf.list.Opts.Filter|fun(ctx: my.buf.list.Opts.FilterContext): boolean|nil` 可选的过滤器，或 `nil` 表示全部。
  ---   - `my.buf.list.Opts.Filter`:
  ---     - pattern: `string|string[]`
  ---     - mode: `"filetype"|"glob"|"regex"`
  ---     - filter?: `fun(ctx: my.buf.list.Opts.Filter.FilterContext): boolean|nil`
  --- - listed?: `boolean`(default: `true`) buflisted
  function M.list(opts)
    vim.validate("opts", opts, "table", true)
    opts = opts or {}
    vim.validate("opts.filter", opts.filter, { "table", "function" }, true)
    local items = format_items(get_buf_items(opts))
    local buf = vim.api.nvim_create_buf(false, true)
    local win = vim.api.nvim_open_win(buf, false, {
      relative = "laststatus",
      anchor = "SW",
      row = 0,
      col = 0,
      height = #items,
      width = 10000,
      style = "minimal",
      border = {
        " ",
        { " ", "MsgSeparator" },
        " ",
        "",
        "",
        "",
        "",
        "",
      },
    })
    vim.api.nvim_buf_set_name(buf, "[Buflist]")
    vim.api.nvim_set_option_value("winhl", "Normal:MsgArea", { scope = "local", win = win })
    vim.api.nvim_set_option_value("winfixbuf", true, { scope = "local", win = win })
    vim.api.nvim_set_option_value("wrap", true, { scope = "local", win = win })
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, items)
    vim.api.nvim_set_option_value("modifiable", false, { scope = "local", buf = buf })
    vim.api.nvim_set_option_value("filetype", "buflist", { scope = "local", buf = buf })
    local group = vim.api.nvim_create_augroup("my.buf.list.ui", { clear = true })

    local function close()
      vim.api.nvim_del_augroup_by_id(group)
      vim.api.nvim_win_close(win, true)
      vim.api.nvim_buf_delete(buf, { force = true })
    end

    vim.keymap.set("n", "q", close, { buf = buf, nowait = true })
    vim.keymap.set("n", "<cr>", function() end, { buf = buf })
    vim.keymap.set("n", "%", function() end, { buf = buf })
    vim.api.nvim_create_autocmd("WinLeave", {
      group = group,
      callback = function()
        if vim.api.nvim_get_current_win() == win then
          close()
          return true
        end
      end,
    })
  end
end

return M
