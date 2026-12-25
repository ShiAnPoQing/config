--[[
选项类型:
  global
  global or local to buffer
  global or local to window
  global or local to tabpage
  local to buffer
  local to window
  local to tabpage

每个选项都有 local value 和 global value 以及 effect value
- global value: 在 vim 下(或在每个 scope 下)的所有 buffer  共享一个全局值，归 vim(或每个 scope) 所属
- local value: 每个 buffer 在每个 scope 下独享一个本地值，归每个 buffer 所属
- effect value: 最终生效的选项值

local to buffer:
  1. effect value: 等同 local value
  2. local value: 默认使用 global value 进行初始化(相当于显式设置)，每个 buffer 独享一个本地值，归每个 buffer 所属
  3. global value: 在 vim 下所有 buffer 共享，只用于 local value 的初始化

global or local to buffer: effect value = local value(显式设置时) or global value(未显式设置时)
  1. effect value:
    1. 当未显式设置 local value 时，等同 global value
    2. 当显式设置 local value 时，等同 local value
  2. local value: 默认不会初始化(相当于未显式设置)，每个 buffer 独享一个本地值，归每个 buffer 所属
  3. global value: 在 vim 下所有 buffer 共享，作为未显式设置 local value 时的 fallback value

local to window:
  1. effect value: 等同 local value
  2. local value: 默认使用 global value 进行初始化(相当于显式设置)，每个 buffer 在每个 window 下独享一个本地值，归每个 buffer 所属
  3. global value: 在每个 window 下显示的所有 buffer 共享，只用于每个 buffer 在每个 window 下的 local value 的初始化

global or local to window:
  1. effect value:
    1. 当未显式设置 local value 时，等同 global value
    2. 当显式设置 local value 时，等同 local value
  2. local value: 默认不会初始化(相当于未显式设置)，每个 buffer 在每个 window 下独享一个本地值，归每个 buffer 所属
  3. global value: 所有 buffer 共享，作为未显式设置 local value 时的 fallback value

local to tabpage:
  1. effect value: 等同 local value
  2. local value: 默认使用 global value 进行初始化(相当于显式设置)，每个 buffer 在每个 tabpage 下独享一个本地值，归每个 buffer 所属
  3. global value: 在每个 tabpage 下显示的所有 buffer 共享，只用于每个 buffer 在每个 tabpage 下的 local value 的初始化

global or local to tabpage:
  1. effect value:
    1. 当未显式设置 local value 时，等同 global value
    2. 当显式设置 local value 时，等同 local value
  2. local value: 默认不会初始化(相当于未显式设置)，每个 buffer 在每个 tabpage 下独享一个本地值，归每个 buffer 所属
  3. global value: 所有 buffer 共享，作为未显式设置 local value 时的 fallback value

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

---------------------------------------------------------------------------------------------------
< 的语义: "引用全局值"
:setlocal {option}<        → [所有选项]:           copy(global)
:set      {option}<        → [global-local 选项]:  unset local → 跟随全局
                             [纯 local 选项]:      copy(global)

= 的语义: "赋空值"（仅字符串合法）
:set      {option}=        → [所有选项]:           local="" 且 global=""
:setlocal {option}=        → [global-local 选项]:  unset local → 跟随全局
                             [纯 local 选项]:      local=""
---------------------------------------------------------------------------------------------------
vim.opt           :set 的 lua 实现
vim.opt_local     :setlocal 的 lua 实现
vim.opt_global    :setglobal 的 lua 实现
------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
API: nvim_set_option_value

scope=global                :setglobal(vim.go)                          global
scope=global, buf={buf}     :setglobal(vim.go)                          local to buffer/global or local to buffer
scope=global, win={win}     :setglobal(vim.go)                          local to window/global or local to window
scope=global, tab={tab}     :setglobal(vim.go)                          global or local to tabpage

scope=local                 :setlocal                                   ALL
scope=local, buf={buf}      :setlocal(vim.bo[{buf}])                    local to buffer/global or local to buffer
scope=local, win={win}      :setlocal(vim.wo[{win}][0])                 local to window
                            :setlocal(vim.wo[{win}][0])                 global or local to window
scope=local, tab={tab}      :setlocal                                   global or local to tabpage

scope=nil                   :set(vim.o)                                 ALL
scope=nil, buf={buf}        :setlocal(vim.bo[{buf}])                    local to buffer/global or local to buffer
scope=nil, win={win}        :set(vim.wo[{win}])                         local to window
                            :setlocal(vim.wo[{win}])                    global or local to window
scope=nil, tab={tab}        :setlocal                                   global or local to tabpage
------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
vim.o             global                                     :set        设置 global value                  && 设置 local value
                  local to buffer                            :set        设置 global value                  && 设置 current buffer local value
                  global or local to buffer                  :set        设置 global value                  && 设置 current buffer local value
                  local to window                            :set        设置 global value[current window]  && 设置 current window local value
                  global or local to window                  :set        设置 global value                  && 设置 current window local value
                  local to tabpage                           :set        设置 global value[current tabpage] && 设置 current tabpage local value
                  global or local to tabpage                 :set        设置 global value                  && 设置 current tabpage local value

vim.go            global/local to buffer/global or local to buffer/global or local to window/global or local to tabpage
                                                             :setglobal  设置 global value
                  local to window                            :setglobal  设置 global value[current window]
                  local to tabpage                           :setglobal  设置 global value[current tabpage]

vim.bo[{buf}]     local to buffer/global or local to buffer  :setlocal   设置 {buf} local value

vim.wo[{win}]     local to window                            :set        设置 {win} local value && 设置 {win} global value
                  global or local to window                  :setlocal   设置 {win} local value

vim.wo[{win}][0]  local to window                            :setlocal   设置 {win} local value
                  global or local to window                  :setlocal   设置 {win} local value
------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
ALL                                            vim.o                              {}                                      :set
ALL                                            vim.go                             {scope="global"}                        :setglobal
local to buffer/global or local to buffer      vim.bo[{buf}]                      {scope="local" or nil, buf=buf}         :setlocal
local to window:                               vim.wo[{win}]                      {scope=nil, win=win}                    :set
                                               vim.wo[{win}][0]                   {scope="local", win=win}                :setlocal
global or local to window:                     vim.wo[{win}] = vim.wo[{win}][0]   {scope="local" or nil, win=win}         :setlocal
------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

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

--[[
:h indent.txt
:h 'autoindent'
:h 'smartindent'
:h 'cindent'
:h 'cinkeys'
:h 'cinoptions'
:h 'cinwords'
:h 'cinscopedecls'
:h 'indentexpr'
:h 'indentkeys'

如果启用或非空('indentexpr')，每一个都会覆盖前一个

local to buffer  'autoindent'  使用前一行的缩进
local to buffer  'smartindent' 类似 'autoindent'，但也识别一些 C 语法以在适当位置增加/减少缩进
local to buffer  'cindent'     比其他两个更聪明地工作，并可配置为不同的缩进风格，并不适用于每种代码场景
local to buffer  'indentexpr'  最灵活的: 求值一个表达式来计算一行的缩进。当非空时此方法覆盖其他方法

默认置位 'autoindent': 开始新行时从当前行复制缩进 <CR> o O
  删除缩进:
    1. 除了 <BS> 或 CTRL-D 之外没有输入任何内容，然后输入 <Esc>、CTRL-O 或 <CR>，缩进再次被删除。
    2. 将光标移动到另一行具有相同的效果

如果置位 'smartindent': 开始新行时进行智能自动缩进, 通常使用 'smartindent' 时也应开启 'autoindent'

- 以 '{' 结尾的行后
- 在以 'cinwords' 中的关键字开头的行之后
- 在以 "}" 开头的行之前（仅使用 "O" 命令时）
- 当在新行中输入 '}' 作为第一个字符时，该行获得与匹配的 "{" 相同的缩进
- 当在新行中输入 '#' 作为第一个字符时，移除该行的缩进， '#' 放在第一列。下一行恢复缩进
  使用 ">>" 命令时，以 '#' 开头的行不右移


如果置位 'cindent': 启用自动 C 程序缩进

  'cinkeys'       指定在插入模式下哪些键触发重新缩进。
                  default: "0{,0},0),0],:,0#,!^F,o,O,e"
                  "0{"  如果你在一行中输入 "{" 作为第一个字符
                  "0}"  如果你在一行中输入 "}" 作为第一个字符
                  "0)"  如果你在一行中输入 ")" 作为第一个字符
                  "0]"  如果你在一行中输入 "]" 作为第一个字符
                  ":"   如果你在标签或 case 语句后输入 ":"
                  "0#"  如果你在一行中输入 "#" 作为第一个字符
                  "!^F" 如果你输入 CTRL-F (它不会被插入)
                  "o"   如果你在任何地方输入 <CR> 或使用 "o" 命令 (不在插入模式中!)
                  "O"   如果你使用 "O" 命令 (不在插入模式中!)
                  "e"   如果你在行首为 "else" 输入第二个 'e'
  'cinoptions'    设置你偏好的缩进风格。

  'cinwords'      定义在下一行开始额外缩进的关键字。
                  default: "if,else,while,do,for,switch"
                  注意 'ignorecase' 不用于 'cinwords'。如果大小写不重要，同时包含关键字的大写和小写： "if,If,IF"
  'cinscopedecls' 定义被识别为 C++ 作用域声明的字符串。
                  default: "public,protected,private"

如果 'indentexpr' 非空: 求值以获得行正确缩进的表达式

  'indentkeys'    指定在插入模式下哪些键触发重新缩进。
                  default: "0{,0},0),0],:,0#,!^F,o,O,e"
--]]

-- use nvim-treesitter
-- FileTtype: vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"

-- as fallback
vim.o.autoindent = true
vim.o.smartindent = true
-- copyindent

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

--[[
--]]
