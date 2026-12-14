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
vim.o.clipboard = "unnamedplus"
-- 如果在此毫秒数内没有键入任何内容，交换文件将被写入磁盘
vim.o.updatetime = 500
-- 在 TUI 中启用 24 位 RGB 颜色。
vim.o.termguicolors = true
-- 记住 ":" 命令的历史记录和以前的搜索模式的历史记录
vim.o.history = 500
-- 在屏幕的最后一行显示（部分）命令
vim.o.showcmd = true
vim.o.title = true
vim.o.titlestring = "MuHuiXueLuoAnPoQing"
vim.o.showmode = false

-- vim.go.cmdheight = 1
vim.o.cmdheight = 1
-- 在开始新行时（在插入模式下键入 <CR> 或使用 "o" 或 "O" 命令）从当前行 复制缩进
-- vim.go.autoindent = true
vim.o.autoindent = true
-- 启用自动 C 程序缩进
-- vim.go.cindent = true
vim.o.cindent = true
-- 在开始新行时进行智能自动缩进
-- vim.go.smartindent = true
vim.o.smartindent = true
-- 当前窗口的最小列数
vim.o.winwidth = 2
vim.o.winaltkeys = "no"
--- 不能保证 intro window 显示行号，
--- 似乎被覆盖了，导致该 window 即使切换了 buffer，也不会显示行号
-- 显示行号
-- vim.go.number = true
-- 保证 intro 页面也显示行号
vim.o.number = true
-- 显示相对行号
-- vim.go.relativenumber = true
vim.o.relativenumber = true
-- 高亮显示其所有匹配项
vim.o.hlsearch = true
-- 在键入搜索命令时，显示到目前为止键入的模式匹配的位置
vim.o.incsearch = true
-- 在搜索模式、|cmdline-completion|、在标签文件中搜索、|expr-==| 以及插入模式补全 |ins-completion| 中忽略大小写
vim.o.ignorecase = true
-- 如果搜索模式包含大写字符，则覆盖 'ignorecase' 选项
vim.o.smartcase = true
-- vim.go.concealcursor = ""
vim.o.concealcursor = ""
-- vim.go.cursorline = false
vim.o.cursorline = false
-- vim.go.linebreak = false
vim.o.linebreak = false
vim.o.ruler = true
-- vim.go.conceallevel = 0
vim.o.conceallevel = 0
-- vim.go.list = true
vim.o.list = true
-- vim.go.autoread = true
vim.o.autoread = true
-- vim.go.signcolumn = "yes:2"
-- vim.o.signcolumn = "yes:2"
vim.o.laststatus = 3

-- vim.go.tabstop = 2
vim.o.tabstop = 2
-- vim.go.softtabstop = 2
vim.o.softtabstop = 2
-- vim.go.shiftwidth = 2
vim.o.shiftwidth = 2
-- vim.go.expandtab = true
vim.o.expandtab = true
-- vim.go.smarttab = true
vim.o.smarttab = true

-- vim.go.wrap = false
vim.o.wrap = false
-- vim.go.showbreak = "󱞩 "
vim.o.showbreak = "󱞩 "
-- vim.go.scrolloff = 0
vim.o.scrolloff = 0
-- vim.go.swapfile = false
vim.o.swapfile = false
vim.o.backup = false
-- vim.go.undofile = true
vim.o.undofile = true
vim.o.timeout = false
-- vim.o.pumheight = 8
vim.o.helplang = "cn"
-- vim.go.matchpairs = "(:),{:},[:],<:>,【:】,《:》,（:）,`:`"
vim.o.matchpairs = "(:),{:},[:],<:>,【:】,《:》,（:）,`:`"
-- vim.go.formatoptions = "jcroqql/"
vim.o.formatoptions = "jcroqql/"
-- vim.go.fillchars = "vert:│,horiz:─,fold: ,foldopen:,foldsep: ,foldclose:"
vim.o.fillchars = "vert:│,horiz:─,fold: ,foldopen:┌,foldsep:│,foldclose:"
-- vim.o.fillchars = "vert:│,horiz:─,fold: ,foldopen:,foldsep:│,foldclose:"
-- vim.go.virtualedit = "none"
vim.o.virtualedit = "none"
-- vim.go.textwidth = 0
vim.o.textwidth = 0
-- 设置分割窗口新窗口的位置
vim.o.splitbelow = true
vim.o.splitright = true
-- vim.go.listchars = "extends:⭆,tab:󰌥󰌒,trail:·"
vim.o.listchars = "extends:⭆,tab:󰌥󰌒,trail:·"
-- ⣿
-- vim.o.guicursor = "n-v-c:block,i-ci-ve:ver25,r-cr:hor20,o:hor50,a:blinkwait700-blinkoff400-blinkon250-Cursor/lCursor,sm:block-blinkwait175-blinkoff150-blinkon175"
-- vim.o.guicursor = "n-v-sm:block,i-c-ci-ve:ver25,r-cr-o:hor20,t:ver25-blinkon500-blinkoff500-TermCursor"

vim.o.smoothscroll = true

require("option.fold")
require("option.tabline")
