--[[
选项类型:
  global
  global or local to buffer
  global or local to window
  global or local to tabpage
  local to buffer
  local to window

选项类型分类: 即选项是对哪种实例起作用的
  1. 面向 neovim 实例: global
  2. 面向 buffer 实例: local to buffer/global or local to buffer
  3. 面向 window 实例: local to window/global or local to window
  4. 面向 tabpage 实例: global or local to tabpage

面向同种类型的每个实例都有两个 value 表:
  1. local value 表: 最终生效的选项值从该表访问得出
  2. global value 表:
    1. 用于该实例的 local value 表的 copy 或 fallback，
    2. 用于未来实例的 global value 表的 copy 或 ref

对于 local to buffer/local to window
  1. A global value table === copy(B global value table)
  2. A local value table === copy(A global value table)，
  3. A global value table 作为 copy 模板
  -----------------------------------------------------
  B: global value table →(copy) → local value table →(change) →(change) ...
            ↓(change)
            ↓(change)
            ↓(copy)
  A: global value table →(copy) → local value table →(change) →(change) ...
            ↓(change)
            ↓(change)
            ↓(copy)
  C: global value table →(copy) → local value table
  -----------------------------------------------------


对于 global or local to buffer/global or local to window/global or local to tabpage
  1. A global value table === B global value table
  2. A local value table === { __index = A global value table }
  3. A global value table 作为 ref 模板
  -----------------------------------------------------
  B: global value table ←(fallback) local value table →(change) →(reset) → fallback to global value
            ↓(ref)
  A: global value table ←(fallback) local value table →(change) →(reset) → fallback to global value
            ↓(ref)
  C: global value table ←(fallback) local value table
  -----------------------------------------------------

1. 面向 neovim 实例: 强调选项值的一致性
  1. global: local 和 global 公用一个 value 表

     global_value_table = {}
     local_value_table = global_value_table

2. 面向 buffer 实例: 强调 buffer 选项值的独立性
  1. local to buffer: 强调 buffer 选项值的独立性

     global_value_table = {}
     buffer1_global_value_table = copy(global_value_table)
     buffer1_local_value_table = copy(buffer1_global_value_table)
     buffer2_global_value_table = copy(buffer1_global_value_table)
     buffer2_local_value_table = copy(buffer2_global_value_table)

  2. global or local to buffer: 强调显式指定选项值的独立性, 强调未显式指定选项值的共享性

     global_value_table = {}
     buffer1_global_value_table = global_value_table
     buffer1_local_value_table = { __index = buffer1_global_value_table }
     buffer2_global_value_table = buffer1_global_value_table = global_value_table
     buffer2_local_value_table = { __index = buffer2_global_value_table }

2. 面向 window 实例: 强调 window 选项值的独立性
  1. local to window: 强调 window 选项值的独立性

     global_value_table = {}
     window1_global_value_table = copy(global_value_table)
     window1_local_value_table = copy(window1_global_value_table)
     window2_global_value_table = copy(window1_global_value_table)
     window2_local_value_table = copy(window2_global_value_table)

  2. global or local to window: 强调显式指定选项值的独立性, 强调未显式指定选项值的共享性
     global value 表用于 local value 表的 fallback

     global_value_table = {}
     window1_global_value_table = global_value_table
     window1_local_value_table = { __index = window1_global_value_table }
     window2_global_value_table = window1_global_value_table = global_value_table
     window2_local_value_table = { __index = window2_global_value_table }

2. 面向 tabpage 实例:
  1. global or local to tabpage: 强调显式指定选项值的独立性, 强调未显式指定选项值的共享性
     global value 表用于 local value 表的 fallback

     global_value_table = {}
     tabpage1_global_value_table = global_value_table
     tabpage1_local_value_table = { __index = tabpage1_global_value_table }
     tabpage2_global_value_table = tabpage1_global_value_table = global_value_table
     tabpage2_local_value_table = { __index = tabpage2_global_value_table }

---------------------------------------------------------------------------------------------------
              命令         全局值    本地值     条件
       :set option=value    设置      设置
  :setlocal option=value    -         设置
 :setglobal option=value    设置      -

       :set option?         -         显示    本地值已设置
       :set option?         显示      -       本地值未设置
  :setlocal option?         -         显示
 :setglobal option?         显示      -
---------------------------------------------------------------------------------------------------
:set              设置 local value  设置 global value
:setlocal         设置 local value
:setglobal        设置 global value

vim.opt           :set 的 lua 实现
vim.opt_local     :setlocal 的 lua 实现
vim.opt_global    :setglobal 的 lua 实现

缺点: 无法指定实例
------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
vim.o             global                                     :set        设置 global value && 设置 local value
                  local to buffer/global or local to buffer  :set        设置 global value && 设置 current buffer local value
                  local to window/global or local to window  :set        设置 global value && 设置 current window local value
                  global or local to tabpage                 :set        设置 global value && 设置 current tabpage local value

vim.go            ALL                                        :setglobal  设置 global value

vim.bo[{buf}]     local to buffer/global or local to buffer  :setlocal   设置 {buf} local value

vim.wo[{win}]     local to window                            :set        设置 {win} local value && 设置 global value
                  global or local to window                  :setlocal   设置 {win} local value

vim.wo[{win}][0]  local to window                            :setlocal   设置 {win} local value
                  global or local to window                  :setlocal   设置 {win} local value
------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
API: nvim_set_option_value

scope=nil                   :set              global
scope=nil, buf={buf}        :set              local to buffer/global or local to buffer
scope=nil, win={win}        :set              local to window/global or local to window
scope=nil, tab={tab}        :set              global or local to tabpage

scope=global                :setglobal        global
scope=global, buf={buf}     :setglobal        local to buffer/global or local to buffer
scope=global, win={win}     :setglobal        local to window/global or local to window
scope=global, tab={tab}     :setglobal        global or local to tabpage

scope=local                 :setlocal         global
scope=local, buf={buf}      :setlocal         local to buffer/global or local to buffer
scope=local, win={win}      :setlocal         local to window/global or local to window
scope=local, tab={tab}      :setlocal         global or local to tabpage


:set
  set wildignore=*.o,*.a,__pycache__
  vim.o.wildignore = '*.o,*.a,__pycache__'
  vim.opt.wildignore = { '*.o', '*.a', '__pycache__' }

:set+=
  vim.opt.wildignore:append { "*.pyc", "node_modules" }

:set^=
  vim.opt.wildignore:prepend { "new_first_value" }

:set-=
  vim.opt.wildignore:remove { "node_modules" }

Get:
  echo wildignore
  print(vim.o.wildignore)
  print(vim.opt.wildignore:get())
--]]

vim.o.autowrite = false
-- autowriteall
vim.o.autoread = true

--[[
clipboard

"   无名寄存器
*   Linux 鼠标选择寄存器
+   Linux 系统剪切板寄存器

1. {}
setter: d s c x y → 无名寄存器
getter: p P       ← 无名寄存器

2. { unnamed }
setter: d s c x y → 无名寄存器 == *
getter: p P       ← 无名寄存器 == *
┌──────┬──────┐
│getter│setter│
├──────┼──────┤
│  *   │  *   │
└──────┴──────┘

3. { unnamedplus }
setter: d s c x y → 无名寄存器 == +
getter: p P       ← 无名寄存器 == +
┌──────┬──────┐
│getter│setter│
├──────┼──────┤
│  +   │  +   │
└──────┴──────┘

4. { unnamed, unnamedplus }
setter: d s c x y → 无名寄存器 == * == +
getter p P        ← 无名寄存器 == +
┌──────┬──────┐
│getter│setter│
├──────┼──────┤
│  +   │  +   │
├──────┼──────┤
│      │  *   │
└──────┴──────┘
缺点：当 * != + 时，容易丢失 *
--]]
vim.o.clipboard = "unnamedplus"
-- 如果在此毫秒数内没有键入任何内容，交换文件将被写入磁盘
vim.o.updatetime = 500
-- 在 TUI 中启用 24 位 RGB 颜色。
vim.o.termguicolors = true
-- 记住 ":" 命令的历史记录和以前的搜索模式的历史记录
vim.o.history = 500

vim.o.cmdheight = 1
-- cmdwinheight

-- colorcolumn
-- columns
vim.o.cursorline = false
-- cursorlineopt
-- cursorbind
-- cursorcolumn

-- preserveindent

vim.o.autoread = true
vim.o.laststatus = 3

-----------------------------------------------------------------------
-- Edit
-----------------------------------------------------------------------
-- virtualedit
vim.o.virtualedit = "none"
-- winaltkeys
vim.o.winaltkeys = "no"

-- startofline
-- backspace
-- whichwrap

-----------------------------------------------------------------------
-- 撤销/撤销文件
-----------------------------------------------------------------------
vim.o.undofile = true -- local to buffer
-- vim.o.undodir = "$XDG_STATE_HOME/nvim/undo//"
vim.o.undolevels = 1000 -- global or local to buffer
-- vim.o.undoreload = 1000

-----------------------------------------------------------------------
-- Keymap
-----------------------------------------------------------------------
-- 永远等待映射序列完成
vim.o.timeout = false
-- timeoutlen

-----------------------------------------------------------------------
-- Mouse
-----------------------------------------------------------------------
-- "n,v,i,c,h"
vim.o.mouse = "a"
-- mousefocus
-- mousehide
-- mousemodel
-- mousemoveevent
-- mousescroll
-- mousetime
-- vim.go.matchpairs = "(:),{:},[:],<:>,【:】,《:》,（:）,`:`"
vim.o.matchpairs = "(:),{:},[:],<:>,【:】,《:》,（:）,`:`"
-- vim.go.formatoptions = "jcroqql/"
vim.o.formatoptions = "jcroqql/"
-----------------------------------------------------------------------
--  signcolumn
-----------------------------------------------------------------------

-- 显示行号
vim.o.number = true -- local to window
-- 显示相对行号
vim.o.relativenumber = true -- local to window
-- 行号的最小列数
vim.o.numberwidth = 4 --- local to window

-----------------------------------------------------------------------
-- Window
-----------------------------------------------------------------------
-- 窗口不是当前窗口时的最小宽度
-- winminwidth
-- 窗口不是当前窗口时的最小高度
-- winminheight
-- 当前窗口的最小宽度
vim.o.winwidth = 20
-- winheight: 设置当前窗口的最小高度
vim.o.winheight = 1
-- splitbelow: 分割窗口是否将把新窗口放在当前窗口下方 :split
vim.o.splitbelow = true
-- splitright: 分割窗口将把新窗口放在当前窗口右侧 :vsplit
vim.o.splitright = true

-- 窗口本地高亮
-- winhighlight -- local to window
-- winfixwidth -- local to window(local-noglobal)
-- winfixheight -- local to window(local-noglobal)
-- winpinned -- local to window(local-noglobal)
-- winbar -- global or local to window

-----------------------------------------------------------------------
-- Float window
-----------------------------------------------------------------------
-- winblend -- local to window
-- winborder

-----------------------------------------------------------------------
-- Scroll
-----------------------------------------------------------------------
-- window
-- scroll
-- scrollback
-- scrollbind
-- scrolljump
-- scrolloff
-- scrolloffpad
-- scrollopt
-- sidescroll
-- sidescrolloff
-- 按屏幕行滚动
vim.o.smoothscroll = true -- local to window
vim.o.scrolloff = 0

-----------------------------------------------------------------------
-- Display
-----------------------------------------------------------------------
vim.o.list = true
vim.o.listchars = "extends:⭆,tab:󰌥󰌒,trail:·"

vim.o.fillchars = "vert:│,horiz:─,fold: ,foldopen:┌,foldsep:│,foldclose:"
-- display

vim.o.showcmd = true
vim.o.showcmdloc = "last"

vim.o.showmode = false

vim.o.concealcursor = ""
vim.o.conceallevel = 0

vim.o.ruler = true
-- rulerformat

-- shortmess
-- showfulltag

-----------------------------------------------------------------------
-- Search
-----------------------------------------------------------------------
-- 高亮显示其所有匹配项
vim.o.hlsearch = true
-- 在键入搜索命令时，显示到目前为止键入的模式匹配的位置
vim.o.incsearch = true
-- 在搜索模式、|cmdline-completion|、在标签文件中搜索、|expr-==| 以及插入模式补全 |ins-completion| 中忽略大小写
vim.o.ignorecase = true
-- 如果搜索模式包含大写字符，则覆盖 'ignorecase' 选项
vim.o.smartcase = true

-----------------------------------------------------------------------
-- Misc
-----------------------------------------------------------------------
vim.o.title = true
-- title
-- titlelen
-- titleold
-- titlestring

-----------------------------------------------------------------------
--  help
-----------------------------------------------------------------------
-- 默认中文帮助文档(自维护)
vim.o.helplang = "cn"
-- 打开帮助窗口时的最小高度
vim.o.helpheight = 20
-- helpfile

-----------------------------------------------------------------------
-- 缩进
-----------------------------------------------------------------------
--[[
shiftwidth: integer, default: 8                         local to buffer
        << >>

shiftround: boolean, default: false                     global
        是否将缩进舍入到 'shiftwidth' 的倍数
--]]
vim.o.shiftwidth = 2 -- 缩进宽度 2
vim.o.shiftround = true -- 将缩进舍入到 'shiftwidth' 的倍数
--[[
tabstop: integer, default 8                             local to buffer
        水平制表符的显示宽度

vartabstop                                              local to buffer
        略
--]]
vim.o.tabstop = 2
--[[
softtabstop: integer, default: 0                        local to buffer
        按 <Tab> 键将光标移动到下一个软制表位，
        而不是插入字面制表符

varsofttabstop                                          local to buffer
        略
--]]
vim.o.softtabstop = 2 -- 2 列分隔软制表位
--[[
smarttab: boolean, default: true                        global
        前导空白缩进是否遵循 'shiftwidth'
--]]
vim.o.smarttab = true
--[[
expandtab: boolean, default: false                      local to buffer
        是否使用空格替代水平制表符
--]]
vim.o.expandtab = true

vim.o.autoindent = true
-- indentexpr
-- indentkeys
-- 启用自动 C 程序缩进
-- vim.o.cindent = true
-- copyindent
-- cinkeys
-- cinoptions
-- cinwords
-- 在开始新行时进行智能自动缩进
vim.o.smartindent = true

-----------------------------------------------------------------------
-- Line wrap & Line break
-----------------------------------------------------------------------
vim.o.wrap = false
vim.o.linebreak = false
-- breakat
-- breakindent
-- breakindentopt
vim.o.showbreak = "󱞩 "

-- line break
--[[
1. 'textwidth': 固定列宽断行
2. 'wrapmargin': (屏幕宽度 - 'wrapmargin') 断行
--]]
vim.o.textwidth = 0
vim.o.wrapmargin = 0

-----------------------------------------------------------------------
-- Buffer
-----------------------------------------------------------------------

-- filetype
-- bufhidden
-- buflisted
-- buftype
-- busy
-- modifiable
-- modified
-- readonly

-----------------------------------------------------------------------
-- 备份
-----------------------------------------------------------------------
-- backup
vim.o.backup = false
-- backupcopy
-- backupdir
-- backupext
-- backupskip

-----------------------------------------------------------------------
-- Modeline
-----------------------------------------------------------------------
-- modeline
-- modelineexpr
-- modelines

-- wrapscan
-- autochdir

-- background

-- belloff
-- errorbells
-- visualbell
-- warn

-- cdhome
-- cdpath

-- cedit

-- channel

-- chistory
-- lhistory

-- confirm
-- cpoptions

-- define

-- directory
-- swapfile
-- updatecount
-- updatetime

-- digraph

-- equalalways
-- eadirection

-- encoding
-- fileencoding
-- fileencodings
-- fileformat
-- fileformats
-- fileignorecase

-- equalprg

-- errorfile
-- errorformat

-- eventignore
-- eventignorewin

-- exrc

-- findfunc

-- follow

-- formatexpr
-- formatlistpat
-- formatoptions
-- formatprg

-- fsync

-- grepformat
-- grepprg

-- hidden

-- history

-- hlsearch
-- ignorecase
-- smartcase
-- infercase
-- inccommand
-- incsearch
-- laststatus

-- matchpairs
-- matchtime
-- showmatch

-- icon
-- iconstring

-- iminsert
-- imsearch
-- keymap
-- keymodel
-- langmap
-- langremap

-- isfname
-- isident
-- iskeyword
-- include
-- includeexpr

-- joinspaces

-- jumpoptions

-- keywordprg

-- langmenu

-- lazyredraw

-- lisp
-- lispoptions
-- lispwords

-- loadplugins

-- makeef
-- makeencoding
-- makeprg

-- maxsearchcount

-- menuitems

-- messagesopt

-- more

-- operatorfunc
-- tildeop

-- packlockfile
-- packpath
-- runtimepath

-- paragraphs
-- sections

-- nrformats

-- path

-- quickfixtextfunc

-- quoteescape

-- regexpengine

-- report

-- allowrevins
-- revins
-- rightleft
-- rightleftcmd

-- selection

-- selectmode

-- sessionoptions

-- signcolumn

-- splitkeep

-- statuscolumn
-- statusline

-- suffixes
-- suffixesadd

-- switchbuf
-- winfixbuf

-- termguicolors
-- termpastefilter
-- termsync

-- ttimeout
-- ttimeoutlen
-- ttyfast

-- verbose
-- verbosefile

-- viewdir
-- viewoptions

-- write
-- writeany
-- writebackup
-- writedelay

require("option.fold")
require("option.tabline")

-----------------------------------------------------------------------
-- Tab
-----------------------------------------------------------------------

-- tabclose
-- tabpagemax
-- tabline

-----------------------------------------------------------------------
-- 补全
-----------------------------------------------------------------------
-- complete
-- completefunc
-- completeitemalign
-- completeopt
-- completeslash
-- completetimeout
-- autocomplete
-- autocompletedelay
-- autocompletetimeout
-- dictionary
-- omnifunc
-- thesaurus
-- thesaurusfunc

-- wildchar
-- wildcharm
-- wildignore
-- wildignorecase
-- wildmenu
-- wildmode
-- wildoptions

-----------------------------------------------------------------------
-- 补全菜单
-----------------------------------------------------------------------
-- pumblend
-- pumborder
-- pumheight
-- pummaxwidth
-- pumwidth

-----------------------------------------------------------------------
-- Diff
-----------------------------------------------------------------------
-- diff
-- diffanchors
-- diffexpr
-- diffopt

-----------------------------------------------------------------------
-- Tag
-----------------------------------------------------------------------
-- tagbsearch
-- tagcase
-- tagfunc
-- taglength
-- tagrelative
-- tags
-- tagstack

-----------------------------------------------------------------------
-- Spell
-----------------------------------------------------------------------
-- spell
-- spellcapcheck
-- spellfile
-- spelllang
-- spelloptions
-- spellsuggest

-----------------------------------------------------------------------
-- Syntax
-----------------------------------------------------------------------
-- syntax
-- synmaxcol

-----------------------------------------------------------------------
-- Shell
-----------------------------------------------------------------------
-- shell
-- shellcmdflag
-- shellpipe
-- shellquote
-- shellredir
-- shellslash
-- shelltemp
-- shellxescape
-- shellxquote

-----------------------------------------------------------------------
-- Preview window
-----------------------------------------------------------------------
-- previewheight
-- previewpopup
-- previewwindow

-----------------------------------------------------------------------
-- Shada
-----------------------------------------------------------------------
-- shada
-- shadafile

-----------------------------------------------------------------------
-- Swap file
-----------------------------------------------------------------------
vim.o.swapfile = false

-----------------------------------------------------------------------
-- 注释
-----------------------------------------------------------------------
-- comments
-- commentstring
