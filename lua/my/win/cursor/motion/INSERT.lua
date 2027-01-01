--[[
insert mode motion limits:
  1. A `motion` executed directly while in insert mode (without exiting insert mode) is not considered an `atom`.
  2. Therefore, a `motion` atom can only be generated via the following sequence: `<esc>` -> `Normal mode` -> execute command -> `i/a`. 
  3. This is not considered a single `atom`, but rather three.

    first: stop current insert session(completed)
    second: normal mode motion(completed)
    third: start a new insert session

✓ EXPAECT 1: `my.win.cursor.motion.INSERT`
✓ EXPACET 2: atom `<Cmd>my.win.cursor.motion[{motion}]()<Cr>`
✓ EXPAECT 3:
✓ EXPACET 4: atom `<Cmd>my.win.cursor.motion[{motion}]()<Cr>`
✓ EXPAECT 5
✓ EXPAECT 6
--]]
--- @class my._win.cursor.motion.INSERT
--- @field word_start fun(count: integer, opts?: my.win.cursor.motion.word.Opts)
--- @field word_end fun(count: integer, opts?: my.win.cursor.motion.word.Opts)
--- @field WORD_start fun(count: integer, opts?: my.win.cursor.motion.word.Opts)
--- @field WORD_end fun(count: integer, opts?: my.win.cursor.motion.word.Opts)
--- @field line_start fun(count: integer, opts?: my.win.cursor.motion.line_start.Opts)
--- @field line_end fun(count: integer, opts?: my.win.cursor.motion.line_end.Opts)
--- @field non_blank_line_start fun(count: integer, opts?: my.win.cursor.motion.non_blank_line_start.Opts)
--- @field non_blank_line_end fun(count: integer, opts?: my.win.cursor.motion.non_blank_line_end.Opts)

--- @class my._win.cursor.motion.INSERT
--- @field word_start fun(count: integer, opts?: my.win.cursor.motion.word.Opts)
--- @field word_end fun(count: integer, opts?: my.win.cursor.motion.word.Opts)
--- @field WORD_start fun(count: integer, opts?: my.win.cursor.motion.word.Opts)
--- @field WORD_end fun(count: integer, opts?: my.win.cursor.motion.word.Opts)
--- @field line_start fun(count: integer, opts?: my.win.cursor.motion.line_start.Opts)
--- @field line_end fun(count: integer, opts?: my.win.cursor.motion.line_end.Opts)
--- @field non_blank_line_start fun(count: integer, opts?: my.win.cursor.motion.non_blank_line_start.Opts)
--- @field non_blank_line_end fun(count: integer, opts?: my.win.cursor.motion.non_blank_line_end.Opts)

--- @class my.win.cursor.motion.INSERT
--- @field word_start fun(win: integer, count: integer, opts?: my.win.cursor.motion.word.Opts)
--- @field word_end fun(win: integer, count: integer, opts?: my.win.cursor.motion.word.Opts)
--- @field WORD_start fun(win: integer, count: integer, opts?: my.win.cursor.motion.word.Opts)
--- @field WORD_end fun(win: integer, count: integer, opts?: my.win.cursor.motion.word.Opts)
--- @field line_start fun(win: integer, count: integer, opts?: my.win.cursor.motion.line_start.Opts)
--- @field line_end fun(win: integer, count: integer, opts?: my.win.cursor.motion.line_end.Opts)
--- @field non_blank_line_start fun(win: integer, count: integer, opts?: my.win.cursor.motion.non_blank_line_start.Opts)
--- @field non_blank_line_end fun(win: integer, count: integer, opts?: my.win.cursor.motion.non_blank_line_end.Opts)
local M = {}
local shared = my.win.cursor.motion._shared --[[@as my.win.cursor.motion._shared]]
--- used for motion redirect
local redirect

M.word_end = shared.create_word_motion(function(result)
  return vim.fn.strcharlen(result.text)
end, "byte")
M.WORD_end = shared.create_word_motion(function(result)
  return vim.fn.strcharlen(result.text)
end, "byte", true)
M.word_start = shared.create_word_motion(function()
  return 0
end, "byte")
M.WORD_start = shared.create_word_motion(function()
  return 0
end, "byte", true)

--- @param name string
function M._feed_left_motion(name, win, count, opts)
  local guicursor = vim.o.guicursor
  vim.o.guicursor = "v-c-sm:block,n-i-ci-ve:ver25,r-cr-o:hor20,t:block-blinkon500-blinkoff500-TermCursor"
  vim.api.nvim_feedkeys(vim.keycode("<esc>"), "nt", false)
  my.win.cursor.motion.feed(name, win, count, opts)
  vim.api.nvim_feedkeys(string.format("i%s", vim.keycode("<cmd>setl guicursor=" .. guicursor .. "<cr>")), "nt", false)
end

--- @param name string
function M._feed_right_motion(name, win, count, opts)
  local guicursor = vim.o.guicursor
  vim.o.guicursor = "v-c-sm:block,n-i-ci-ve:ver25,r-cr-o:hor20,t:block-blinkon500-blinkoff500-TermCursor"
  vim.api.nvim_feedkeys(vim.keycode("<esc>"), "nt", false)
  my.win.cursor.motion.feed(name, win, count, opts)
  vim.api.nvim_feedkeys(string.format("a%s", vim.keycode("<cmd>setl guicursor=" .. guicursor .. "<cr>")), "nt", false)
end

--- @param win integer
--- @param count integer
--- @param opts? my.win.cursor.motion.line_start.Opts
function M.line_start(win, count, opts)
  if redirect then
    redirect(win, count, opts)
    redirect = nil
    return
  end
  redirect = function(...)
    my.win.cursor.motion.NORMAL.line_start(...)
  end
  M._feed_left_motion("INSERT.line_start", win, count, opts)
end

--- @param win integer
--- @param count integer
--- @param opts? my.win.cursor.motion.line_start.Opts
function M.line_end(win, count, opts)
  --- don't cascading
  if vim.v.cascading then
    return
  end
  if redirect then
    redirect(win, count, opts)
    redirect = nil
    return
  end
  redirect = function(...)
    my.win.cursor.motion.NORMAL.line_end(...)
  end
  M._feed_right_motion("INSERT.line_end", win, count, opts)
end

--- @param win integer
--- @param count integer
--- @param opts? my.win.cursor.motion.non_blank_line_start.Opts
function M.non_blank_line_start(win, count, opts)
  --- don't cascading
  if vim.v.cascading then
    return
  end
  if redirect then
    redirect(win, count, opts)
    redirect = nil
    return
  end
  redirect = function(...)
    my.win.cursor.motion.NORMAL._is_insert_mode_call_non_blank_line_end = true
    my.win.cursor.motion.NORMAL.non_blank_line_start(...)
  end
  M._feed_left_motion("INSERT.non_blank_line_start", win, count, opts)
end
--- Feedkeys('i') with 't': Produce the correct atom
--- Without 't':
---- {
---   atoms = { {
---        changed = true,
---        cmd = "a",
---        count = 1,
---        keys = "1awithout t\27",
---        lhs = "1awithout t\27",
---        moved = true,
---        pos = { 105, 1 },
---        text = "without t",
---        type = "insert",
---        undoseq = 3116
---      }, {
---        changed = false,
---        cmd = "<Cmd>",
---        keys = "<80><fd>hlua my.win.cursor.motion.non_blank_line_start(0, 0)\n",
---        lhs = "<80><fd>hlua my.win.cursor.motion.non_blank_line_start(0, 0)\n",
---        moved = true,
---        pos = { 105, 10 },
---        text = "lua my.win.cursor.motion.non_blank_line_start(0, 0)",
---        type = "excmd",
---        undoseq = 3116
---      }, {
---        changed = false,
---        cmd = "i",
---        count = 1,
---        keys = "1i\27",
---        lhs = "1i\27",
---        moved = true,
---        pos = { 105, 2 },
---        type = "insert",
---        undoseq = 3116
---      } },
---   changed = true,
---   keys = "1awithout t\27<80><fd>hlua my.win.cursor.motion.non_blank_line_start(0, 0)\n1i\27",
---   lhs = "jkwithout t<80><fc>\4\27<80><fc>\bhr-cr-o:hor20,t:block-blinkon500-blinkoff500-TermCursor\rjk",
---   moved = false,
---   pos = { 105, 1 },
---   type = "mapping",
---   undoseq = 3116
--- }
---
--- With 't':
--- {
---   changed = true,
---   cmd = "i",
---   count = 1,
---   keys = "1iwith t\27",
---   lhs = "ü\4\27ü\bhwith tü\4\27ü\bh",
---   moved = true,
---   pos = { 147, 2 },
---   text = "with t",
---   type = "insert",
---   undoseq = 3141
--- }
--- {
---   changed = false,
---   cmd = "<Cmd>",
---   keys = "ýhlua my.win.cursor.motion.non_blank_line_start(0, 0)\n",
---   lhs = "ýhlua my.win.cursor.motion.non_blank_line_start(0, 0)\n",
---   moved = true,
---   pos = { 159, 5 },
---   text = "lua my.win.cursor.motion.non_blank_line_start(0, 0)",
---   type = "excmd",
---   undoseq = 3157
--- }

--- @param win integer
--- @param count integer
--- @param opts? my.win.cursor.motion.non_blank_line_end.Opts
function M.non_blank_line_end(win, count, opts)
  --- don't cascading
  if vim.v.cascading then
    return
  end
  if redirect then
    redirect(win, count, opts)
    redirect = nil
    return
  end
  redirect = function(...)
    my.win.cursor.motion.NORMAL._is_insert_mode_call_non_blank_line_end = true
    my.win.cursor.motion.NORMAL.non_blank_line_end(...)
  end
  M._feed_right_motion("INSERT.non_blank_line_end", win, count, opts)
end

return M
