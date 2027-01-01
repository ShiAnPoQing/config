# My Neovim Config(纯个人偏好，仅供参考)

## 核心理念: 合理化 → 主动取舍 → 相对合理

> 以合理化为目标，主动取舍，达到相对合理

人话： 我目前没能力让 `neovim` 成为我心目中的 `neovim`，所以我主动退步，追求相对合理

我是一个卑鄙的外乡人

## 与 neovim 理念的不同

### 对 **mode** 的理念的不同

`neovim`:

1. `mode` 是特殊的

1. 部分命令在不同的 `mode` 下执行，在非特殊的地方出现非预期结果(因为 `mode` 该死的特殊性)

`my`:

1. `mode` 是特殊的，但**只在需要特殊的地方特殊**

1. 命令在不同的 `mode` 下执行，非特殊的地方应当出现一致的预期结果(因为 `mode` 特殊性只在特殊的地方)

EXAMPE:

1. `neovim` 认为进入 `insert mode` 到离开 `insert mode` 是一个 `session`(特殊性)， \
   因此 `CmdAtom` 认为 `inesrt session` 是一个完整的原子(这没问题)， \
   但是它会忽略一些在 `insert session` 中执行的命令的 `atom` \
   (尽管它在 `normal mode` 执行时有明确的 `atom`)

1. 这使我不得不通过 `stop insert →  exec command →  start insert` 执行命令(当然这是 `neovim` 推荐的做法)

   1. 首先我认为一个命令如果不涉及 `mode` 特殊性，执行应当是一致的，比如一个 `motion`，移动光标到行首，这对于 `insert mode` 和 `normal mode` 完全具有对称性
      因此通过 `nvim_win_set_cursor` 执行结果相同(的确是相同的)，所以我认为能直接在 `insert mode` 执行的命令，应当在该 `mode` 执行
   1. 其次我接受 `stop insert →  exec command →  start insert`(主动取舍: 我不可能让 `neovim` 变成我理念当中的 `neovim`，所以我主动退步(在追求合理的同时，主动取舍)，) \
      做绕一圈做我本不用绕圈的事情，我接受，但我不能接受的是 `neovim` 对内部没有任何的合理化处理，比如 `<esc>0i`，我接受绕圈(我愿意等时间)，但一次 `pending keys`，`neovim` 却给我光标`|██|`的闪烁问题(总是要等待这样的时间的，有必要这样吗)
   1. 最后，我也接受上述痛点，因为我是卑鄙的外乡人，`<cmd>set guicursor={normal mode shape = insert mode shape}<cr><esc>0i<cmd>set guicursor=old<cr>`

## Command

1. `command` 应当是抽象原子化的

> 任何命令都应当可以被显式定义为一个原子化的 `command`

```
command1 = function()
    delete_cline()
    yank_cline()
    down()
end
define("command1", "command1()")

map("<C-o>", "start_mode1")
map("<space>", "command1", "mode1")
feedkeys("<C-o><space>")

{
    cmd="start_mode1()",
    keys="<C-o>"
}
{
    cmd="command1()",
    keys="<space>",
    atoms={
        {
            cmd="delete_current_line()",
        },
        {
            cmd="yank_current_line()",
        },
        {
            cmd="down()",
        },
    }
}
```

2. `command` 应当只是 `command`，而非 `input`

> `input` 不应被视为 `command`, `input` 只是命令触发器

```
command1 = function()
    feedkeys('ddyyj')
end
define("command1", "command1()")

map("<C-o>", "start_mode1")
map("<space>", "command1", "mode1")
feedkeys("<C-o><space>")

{
    cmd="start_mode1()",
    keys="<C-o>"
}
{
    cmd="command1()",
    keys="<space>",
    atoms={
        {
            cmd="delete_current_line()",
            keys="dd"
        },
        {
            cmd="yank_current_line()",
            keys="yy"
        },
        {
            cmd="down()",
            keys="j"
        }
    }
}
```

```
feedkeys("iHello<esc>")

{
    cmd="start_insert()",
    keys="i",
}
{
    cmd="text('H')",
    keys="H",
    text="H"
}
{
    cmd="text('e')",
    keys="e",
    text="e"
}
{
    cmd="text('l')",
    text="l"
}
{
    cmd="text('l')",
    keys="l",
    text="l"
}
{
    cmd="text('o')",
    keys="o",
    text="o"
}
{
    cmd="stop_insert()",
    keys="<esc>"
}
```

```
insert_session1 = function()
    feedkeys("iHello<esc>")
end
define("insert_session1", "insert_session1()")

{
    cmd="insert_session1()",
    keys="iHello<esc>",
    text="iHello"
    atoms={
        {
            cmd="start_insert()",
            keys="i",
        },
        {
            cmd="text('H')",
            keys="H",
            text="H"
        },
        {
            cmd="text('e')",
            keys="e",
            text="e"
        },
        {
            cmd="text('l')",
            text="l"
        },
        {
            cmd="text('l')",
            keys="l",
            text="l"
        },
        {
            cmd="text('o')",
            keys="o",
            text="o"
        },
        {
            cmd="stop_insert()",
            keys="<esc>"
        }
    }
}
```

```
feedkeys("iHello<esc>")

{
  changed = true,
  cmd = "i",
  count = 1,
  keys = "1iHello\27",
  lhs = "1iHello\27",
  moved = true,
  pos = { 1, 0 },
  text = "Hello",
  type = "insert",
  undoseq = 1
}
```

### `:command`

> 仅个人偏好，优劣参半，无关对错

- `neovim` 认为:

  - 小写字母开头的命令用于内置命令
  - 内置命令不能覆盖
  - 小写字母开头非内置命令的的命令禁止使用
  - 大写字母开头的命令用于用户命令

- 个人认为: 命令平权，用户自由

  - 我认同 `neovim`
  - 但我希望可以自行覆盖或扩展内置命令(至少处在命令行中可行)
  - 我希望可以使用小写字母开头非内置命令的的命令(至少处在命令行中可行)

```lua
my.command.create("pwd", function(ev)
  if not ev.bange then
    -- `:pwd`
    return
  end

  -- `:pwd!` Used for other things
end, { bang = true })

my.command.create("ls", function(ev)
  if not ev.count then
    -- `:ls`
    return
  end

  -- `:0ls` Used for other things
end, { bang = true, count = true})

my.command.buf_create
```

### window command

```
my.win != my.win[0](callable)
my.win == my.win[0](something)
my.win[{win}]

my.win.swap
my.win.swap_buf
...

my.win.util
my.win.cursor
```

### window cursor command

1. `cursor` 是什么:

```
1. cursor      → win cursor
2. multicursor → win buf multicursor
```

2. `cursor` 能干啥:

```
1. set
    1. set
        my.win.cursor.set
    2. motion
        my.win.cursor.motion
2. get
    1. get
        my.win.cursor.get
    2. iter
        my.win.cursor.each
        ...
    3. ...
```

```
my.win.cursor.update
my.win.cursor.update_by_id
my.win.cursor.get
my.win.cursor.get_by_id
my.win.cursor.each
```

#### window cursor motion command

1. `motion` 是什么: 文本规则化移动光标

1. `motion` 的特点：

```
1. mode         区分模式
2. direction    区分方向
3. count        允许计数
```

3. `motion` 有哪些:

```
1. left-right
    1. pattern_pos
            pattern_start
            pattern_end
            pattern_middle
            ...
2. up-down
3. left-right & up-down
```

```
my.win.cursor.motion → ? → my.win.motion

my.win.cursor.motion.NORMAL
my.win.cursor.motion.INSERT
my.win.cursor.motion.COMMAND
my.win.cursor.motion.OPERATOR
my.win.cursor.motion.VISUAL
my.win.cursor.motion.SELECT

my.win.cursor.motion.word_start
my.win.cursor.motion.word_end
my.win.cursor.motion.WORD_start
my.win.cursor.motion.WORD_end

my.win.cursor.motion.line_start
my.win.cursor.motion.line_end
my.win.cursor.motion.non_blank_line_start
my.win.cursor.motion.non_blank_line_end

my.win.cursor.motion.paragraph_start
my.win.cursor.motion.paragraph_end

...
```

## buffer command

```
my.buf = my.buf[0]
my.buf[{buf}]

my.buf.mcursor
my.buf.util

my.buf.search
my.buf.search_position
my.buf.search_word
my.buf.search_word_position
my.buf.search_WORD
my.buf.search_WORD_position

my.buf.trim_lines
```

### buffer multicursor command

```
my.buf.mcursor = my.buf[0].mcursor
my.buf[{buf}].mcursor

my.buf.mcursor.add
my.buf.mcursor.get
my.buf.mcursor.get_by_id
my.buf.mcursor.update
my.buf.mcursor.update_by_id
my.buf.mcursor.del
my.buf.mcursor.del_by_id

my.buf.mcursor.exist

my.buf.mcursor.each
```

## tabpage command

## Mode

## Mapping

映射是基于 `mode` 的

### Mapping sequence

#### Interrupt mapping sequence

> 通过某个映射中断当前映射序列

内置映射：`:h CTRL-C` `:h <Esc>`

问题：

1. `<C-c>` 烦人的消息\
   解决方案：`<cmd>silent normal! \\<C-c><Cr>`
1. 在可视模式下 `<C-c>` 或 `<Esc>` 都会退出可视模式(即使本意是要中断当前映射)

重新设计 `<esc>`：

1. 处于未完成的映射序列中，`<esc>` 应当中断当前映射
1. `fallback`

### Rollback mapping sequence

> 通过某个映射回退当前映射序列

重新设计`<BS>`:

1. 处于按键序列等待状态时，回退已输入的按键
1. 处于计数序列等待状态时，回退已输入的数字
1. 否则，回退原始映射

### Mappings

#### NORMAL mode mappings

1. motion:
   1. pattern motion:
      1. char motion:
         `h`
         `l`
      1. word motion:
         `i(I)`
         `<space>i(<space>I)(<S-Space>I)`
         `<space>o(<space>O)(<S-Space>O)`
         `o(O)`
   1. line motion:
      `j`
      `k`

#### OPERATOR-PENDING mode mappings

#### INSERT mode mappings

#### REPLACE mode mappings

#### VISUAL mode mappings

#### SELECT mode mappings

#### COMMAND mode mappings

#### TERMINAL mode mappings

#### FileType mappings

#### BufType mappings

### Command-line

builtin command
custom command
proxy builtin command(仅对进入 Command-line 执行的 builtin command 有效)
proxy custom command(仅对进入 Command-line 执行的 builtin command 有效)
