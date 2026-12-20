return {
  "ibhagwan/fzf-lua",
  depend = { "nvim-tree/nvim-web-devicons" },
  cmd = { "FzfLua", "FzfDir", "FzfFt", "FzfPlugin", "FzfMultiCursor" },
  before = function()
    vim.api.nvim_create_user_command("FzfMultiCursor", function()
      local fzf_lua = require("fzf-lua")
      local builtin = require("fzf-lua.previewer.builtin")

      -- Inherit from the "buffer_or_file" previewer
      local MyPreviewer = builtin.buffer_or_file:extend()

      function MyPreviewer:new(o, opts, fzf_win)
        MyPreviewer.super.new(self, o, opts, fzf_win)
        setmetatable(self, MyPreviewer)
        return self
      end

      function MyPreviewer:parse_entry(entry_str)
        -- Assume an arbitrary entry in the format of 'file:line'
        local path, line = entry_str:match("([^:]+):?(.*)")
        return {
          path = path,
          line = tonumber(line) or 1,
          col = 5,
        }
      end
      local opts = {
        winopts = {
          title = "MultiCursor",
          -- fullscreen = false,
          -- row = 1,
          -- col = 0.50,
          -- width = 1,
          -- height = 0.5,
          -- -- backdrop = 100,
          -- preview = {
          --   border = "none",
          --   layout = "vertical",
          --   vertical = "down:50%",
          -- },
        },
        previewer = "builtin",
      }
      local lines = {}
      local buf_name = vim.api.nvim_buf_get_name(0)
      for _, mark in ipairs(my.multicursor.get(0, 0, -1)) do
        table.insert(lines, buf_name .. ":" .. mark[2])
      end
      fzf_lua.fzf_exec(lines, opts)
    end, {
      nargs = 0,
    })

    vim.api.nvim_create_user_command("FzfDir", function(ev)
      local fzf_lua = require("fzf-lua")
      local root = ev.args == "" and "." or ev.args
      local opts = {
        winopts = {
          --   title = " Directory ", -- 新增：浮窗标题
          --   title_pos = "center", -- 新增：标题居中
          border = {
            "",
            "",
            "",
            "",
            "",
            " ",
            "",
            "",
          },
        },
        cwd = root,
        fzf_opts = {
          ["--preview"] = [[
          p={};
          p="${p/#\~/$HOME}";
          tree "$p"
          ]],
          ["--preview-window"] = "nohidden,right,50%,noborder",
        },
        actions = {
          ["default"] = function(selected)
            ---@diagnostic disable-next-line: param-type-mismatch
            pcall(vim.cmd, "Explore " .. selected[1])
          end,
        },
        fn_transform = function(x)
          local ansi_codes = require("fzf-lua.utils").ansi_codes

          local display = x

          if vim.startswith(x, ".") then
            display = x:sub(3)
          end

          return ansi_codes.magenta(display)
        end,
      }
      local path = vim.fn.fnamemodify(root, ":p")
      if vim.startswith(path, vim.env.HOME) then
        path = path:gsub(vim.env.HOME, "~")
      end
      opts.prompt = path .. ""
      fzf_lua.fzf_exec("find -mindepth 1 -type d \\( -name .git -print -prune -o -type d -print \\)", opts)
    end, {
      nargs = "?",
      complete = "dir",
    })
    vim.api.nvim_create_user_command("FzfFt", function()
      require("fzf-lua").filetypes()
    end, {})
    vim.api.nvim_create_user_command("FzfPlugin", function(ev)
      local opts = {
        winopts = {
          title = "Plugins",
          row = 1, -- window row position (0=top, 1=bottom)
          col = 0.50,
          width = 1,
          height = 0.5,
          backdrop = 100,
        },
        query = table.concat(ev.fargs, " "),
        fzf_opts = {
          ["--style"] = "minimal",
          ["--with-nth"] = "1",
          ["--delimiter"] = "\t",
          ["--nth"] = "1",
          ["--preview"] = "tree {2}",
          ["--preview-window"] = "nohidden,right,50%",
        },
        actions = {
          ["default"] = function(selected)
            local path = vim.fn.split(selected[1], "\t")[2]
            if path then
              vim.cmd("cd " .. path)
              vim.cmd("e " .. path)
            end
          end,
        },
      }
      local search = string.format(
        "find %s -path '*/pack/*/opt/*' -maxdepth 4 -type d -printf '%%f\\t%%p\\n'",
        ---@diagnostic disable-next-line: param-type-mismatch
        table.concat(vim.opt.packpath:get(), " ")
      )
      require("fzf-lua").fzf_exec(search, opts)
    end, {
      nargs = "*",
    })
  end,
  key = {
    ["<leader>fd"] = {
      "<cmd>FzfDir<CR>",
      "n",
    },
    ["<leader>ff"] = {
      function()
        require("fzf-lua").files()
      end,
      "n",
      desc = "Find Files in Current Working Directory",
    },
    ["<leader>fb"] = {

      function()
        require("fzf-lua").buffers()
      end,
      "n",
      desc = "Find Buffers",
    },
    ["<leader>fll"] = {
      function()
        require("fzf-lua").lines()
      end,
      "n",
      desc = "Fzf Lines",
    },
    ["<leader>flb"] = {
      function()
        require("fzf-lua").blines()
      end,
      "n",
      desc = "Fzf Lines Buffer",
    },
    ["<leader>flo"] = {
      function()
        require("fzf-lua").loclist()
      end,
      "n",
      desc = "Fzf Loclist",
    },
    ["<leader>fts"] = {
      function()
        require("fzf-lua").treesitter()
      end,
      "n",
      desc = "Fzf Treesitter",
    },
    ["<leader>ftb"] = {
      function()
        require("fzf-lua").tabs()
      end,
      "n",
      desc = "Fzf Tabs",
    },
    ["<leader>fag"] = {
      function()
        require("fzf-lua").args()
      end,
      "n",
      desc = "Fzf Args",
    },
    ["<leader>fac"] = {
      function()
        require("fzf-lua").autocmds()
      end,
      "n",
      desc = "Fzf Autocmds",
    },
    ["<leader>fo"] = {
      function()
        require("fzf-lua").oldfiles()
      end,
      "n",
      desc = "Fzf Old Files",
    },
    ["<leader>fq"] = {
      function()
        require("fzf-lua").quickfix()
      end,
      "n",
      desc = "Fzf Quickfix",
    },
    ["<leader>fm"] = {
      function()
        require("fzf-lua").marks()
      end,
      "n",
      desc = "Fzf Marks",
    },
    ["<leader>fss"] = {
      function()
        require("fzf-lua").spell_suggest()
      end,
      "n",
      desc = "Fzf Spell Suggest",
    },
    ["<leader>fsc"] = {
      function()
        require("fzf-lua").spellcheck()
      end,
      "n",
      desc = "Fzf Spell Check",
    },
    ["<leader>fsh"] = {
      function()
        require("fzf-lua").search_history()
      end,
      "n",
      desc = "Fzf Search History",
    },
    ["<leader>fno"] = {
      function()
        require("fzf-lua").nvim_options()
      end,
      "n",
      desc = "Fzf Neovim Options",
    },
    ["<leader>fi"] = {
      function()
        require("fzf-lua").jumps()
      end,
      "n",
      desc = "Fzf Jumps",
    },
    ["<leader>fc"] = {
      function()
        require("fzf-lua").registers()
      end,
      "n",
      desc = "Fzf Registers",
    },
    ["<leader>fk"] = {
      function()
        require("fzf-lua").keymaps()
      end,
      "n",
      desc = "Fzf Keymaps",
    },
    ["<leader>fhl"] = {
      function()
        require("fzf-lua").highlights()
      end,
      "n",
      desc = "Fzf Highlights",
    },
    ["<leader>fht"] = {
      function()
        require("fzf-lua").helptags()
      end,
      "n",
      desc = "Fzf Helptags",
    },
    ["<leader>fz"] = {
      function()
        require("fzf-lua").builtin()
      end,
      "n",
      desc = "Fzf Builtin",
    },
    ["<leader>fg"] = {
      function()
        require("fzf-lua").global()
      end,
      "n",
      desc = "Fzf Global",
    },
    -- Fzf
    ["<leader>fO"] = {
      function()
        require("fzf-lua").resume()
      end,
      "n",
      desc = "Fzf Resume",
    },
    ["<leader>fcc"] = {
      function()
        require("fzf-lua").commands()
      end,
      "n",
      desc = "Find Commands",
    },
    ["<leader>fch"] = {
      function()
        require("fzf-lua").command_history()
      end,
      "n",
      desc = "Find Commands History",
    },
    ["<leader>fcs"] = {
      function()
        require("fzf-lua").colorschemes()
      end,
      "n",
      desc = "Find Color Schemes",
    },
    ["<leader>fcg"] = {
      function()
        require("fzf-lua").changes()
      end,
      "n",
      desc = "Find Changes",
    },
    ["<leader>fcb"] = {
      function()
        require("fzf-lua").combine()
      end,
      "n",
      desc = "Fzf Combine",
    },
    -- ["<leader>tt"] = {
    --   function()
    --     -- require("fzf-lua").tags({ cwd = vim.fn.fnamemodify(vim.fn.tagfiles()[,p:h") })
    --     require("fzf-lua").tags()
    --   end,
    --   "n",
    --   desc = "Tags",
    -- },
    ["<leader>tb"] = {
      function()
        require("fzf-lua").btags()
      end,
      "n",
      desc = "Buffer Tags",
    },
    ["<leader>tgg"] = {
      function()
        require("fzf-lua").tags_grep()
      end,
      "n",
      desc = "Tags Grep",
    },
    ["<leader>tgw"] = {
      function()
        require("fzf-lua").tags_grep_cword()
      end,
      "n",
      desc = "Tags Grep Cword",
    },
    ["<leader>tgW"] = {
      function()
        require("fzf-lua").tags_grep_cWORD()
      end,
      "n",
      desc = "Tags Grep CWORD",
    },
    ["<leader>tgv"] = {
      function()
        require("fzf-lua").tags_grep_visual()
      end,
      "n",
      desc = "Tags Grep Visual",
    },
    ["<leader>tlg"] = {
      function()
        require("fzf-lua").tags_live_grep()
      end,
      "n",
      desc = "Tags Live Grep",
    },
    --- Complete
    ["<leader>cp"] = {
      function()
        require("fzf-lua").complete_path()
      end,
      "n",
      desc = "Complete Path",
    },
    ["<leader>cf"] = {
      function()
        require("fzf-lua").complete_file()
      end,
      "n",
      desc = "Complete File",
    },
    --- Git
    ["<leader>gts"] = {
      function()
        require("fzf-lua").git_status()
      end,
      "n",
      desc = "Git Status",
    },
    ["<leader>gtf"] = {
      function()
        require("fzf-lua").git_files()
      end,
      "n",
      desc = "Git ls-files",
    },
    ["<leader>gtc"] = {
      function()
        require("fzf-lua").git_commits()
      end,
      "n",
      desc = "Git Commits",
    },
    ["<leader>gtbh"] = {
      function()
        require("fzf-lua").git_branches()
      end,
      "n",
      desc = "Git Branches",
    },
    --- Grep
    ["<leader>gg"] = {
      function()
        require("fzf-lua").grep()
      end,
      "n",
      desc = "Grep",
    },
    ["<leader>gw"] = {
      {
        function()
          require("fzf-lua").grep_cword()
        end,
        "n",
      },
      {
        function()
          require("fzf-lua").grep_visual()
        end,
        "x",
      },
      desc = "Grep cword",
    },
    ["<leader>gW"] = {
      function()
        require("fzf-lua").grep_cWORD()
      end,
      "n",
      desc = "Grep CWORD",
    },
    ["<leader>gv"] = {
      function()
        require("fzf-lua").grep_visual()
      end,
      "x",
      desc = "Grep Visual",
    },
    ["<leader>gp"] = {
      function()
        require("fzf-lua").grep_project()
      end,
      "n",
      desc = "Grep Project Line",
    },
    ["<leader>gb"] = {
      function()
        require("fzf-lua").grep_curbuf()
      end,
      "n",
      desc = "Grep Current Buffer Line",
    },
    ["<leader>gq"] = {
      function()
        require("fzf-lua").grep_quickfix()
      end,
      "n",
      desc = "Grep Quickfix",
    },
    ["<leader>gl"] = {
      function()
        require("fzf-lua").grep({ resume = true })
      end,
      "n",
      desc = "Grep Last",
    },
    ["<leader>gj"] = {
      function()
        require("fzf-lua").grep_loclist()
      end,
      "n",
      desc = "Grep Loclist",
    },
    --- Live Grep
    ["<leader>lgg"] = {
      function()
        require("fzf-lua").live_grep()
      end,
      "n",
      desc = "Live Grep",
    },
    ["<leader>lgr"] = {
      function()
        require("fzf-lua").live_grep_resume()
      end,
      "n",
      desc = "Live Grep Resume",
    },
    ["<leader>lgn"] = {
      function()
        require("fzf-lua").live_grep_native()
      end,
      "n",
      desc = "Live Grep Native",
    },
    ["<leader>lgq"] = {
      function()
        require("fzf-lua").lgrep_quickfix()
      end,
      "n",
      desc = "Live Grep Quickfix",
    },
    ["<leader>lgl"] = {
      function()
        require("fzf-lua").lgrep_loclist()
      end,
      "n",
      desc = "Live Grep Localist",
    },
    ["<leader>lgb"] = {
      function()
        require("fzf-lua").lgrep_curbuf()
      end,
      "n",
      desc = "Live Grep Current Buffer",
    },
    --- LSP
    ["<leader>lr"] = {
      function()
        require("fzf-lua").lsp_references()
      end,
      "n",
      desc = "Lsp References",
    },
    ["<leader>lf"] = {
      function()
        require("fzf-lua").lsp_finder()
      end,
      "n",
      desc = "Lsp Finder",
    },
    ["<leader>ldf"] = {
      function()
        require("fzf-lua").lsp_definitions()
      end,
      "n",
      desc = "Lsp Definitions",
    },
    ["<leader>ldl"] = {
      function()
        require("fzf-lua").lsp_declarations()
      end,
      "n",
      desc = "Lsp Declarations",
    },
    ["<leader>lds"] = {
      function()
        require("fzf-lua").lsp_document_symbols()
      end,
      "n",
      desc = "Lsp Document Symbols",
    },
    ["<leader>lws"] = {
      function()
        require("fzf-lua").lsp_workspace_symbols()
      end,
      "n",
      desc = "Lsp Workspace Symbols",
    },
    ["<leader>ws"] = {
      function()
        require("fzf-lua").lsp_live_workspace_symbols()
      end,
      "n",
      desc = "Lsp Live Workspace Symbols",
    },
    ["<leader>ltd"] = {
      function()
        require("fzf-lua").lsp_typedefs()
      end,
      "n",
      desc = "Lsp Typedefs",
    },
    ["<leader>lim"] = {
      function()
        require("fzf-lua").lsp_implementations()
      end,
      "n",
      desc = "Lsp Implementations",
    },
    ["<leader>ldd"] = {
      function()
        require("fzf-lua").diagnostics_document()
      end,
      "n",
      desc = "Lsp Diagnostics Document",
    },
    ["<leader>ldw"] = {
      function()
        require("fzf-lua").diagnostics_workspace()
      end,
      "n",
      desc = "Lsp Diagnostics Workspace",
    },
    ["<leader>lci"] = {
      function()
        require("fzf-lua").lsp_incoming_calls()
      end,
      "n",
      desc = "Lsp Incoming Calls",
    },
    ["<leader>lco"] = {
      function()
        require("fzf-lua").lsp_outgoing_calls()
      end,
      "n",
      desc = "Lsp Outgoing Calls",
    },
    ["<leader>lca"] = {
      function()
        -- require("fzf-lua").register_ui_select()
        require("fzf-lua").lsp_code_actions({
          ---@diagnostic disable-next-line: assign-type-mismatch
          previewer = false,
          silent = true,
        })
      end,
      "n",
      desc = "Lsp Code Actions",
    },
  },
  config = function()
    require("fzf-lua").setup({
      keymap = {
        builtin = {
          ["<C-S-k>"] = "preview-page-up",
          ["<C-S-j>"] = "preview-page-down",
        },
      },
      winopts = {
        row = 1, -- window row position (0=top, 1=bottom)
        -- width = 1,
        height = 1,
        -- fullscreen = true,
        -- backdrop = 80,
        -- layout = "vertical",
        border = {
          "",
          "",
          "",
          "",
          "",
          "",
          "",
          "",
        },
        preview = {
          border = "none",
          -- layout = "vertical",
          vertical = "down:50%",
          -- horizontal = "right:50%",
          scrollbar = false,
        },
      },
      fzf_opts = {
        -- ["--separator"] = " ",
        -- ["--layout"] = "reverse-list",
        ["--border"] = "rounded",
        -- ["--highlight-line"] = true,
      },
      defaults = {
        prompt = "   ",
      },
      actions = {
        -- Below are the default actions, setting any value in these tables will override
        -- the defaults, to inherit from the defaults change [1] from `false` to `true`
        files = {
          -- true,        -- uncomment to inherit all the below in your custom config
          -- Pickers inheriting these actions:
          --   files, git_files, git_status, grep, lsp, oldfiles, quickfix, loclist,
          --   tags, btags, args, buffers, tabs, lines, blines
          -- `file_edit_or_qf` opens a single selection or sends multiple selection to quickfix
          -- replace `enter` with `file_edit` to open all files/bufs whether single or multiple
          -- replace `enter` with `file_switch_or_edit` to attempt a switch in current tab first
          ["enter"] = FzfLua.actions.file_edit_or_qf,
          ["ctrl-s"] = FzfLua.actions.file_split,
          ["ctrl-v"] = FzfLua.actions.file_vsplit,
          ["ctrl-t"] = FzfLua.actions.file_tabedit,
          ["alt-q"] = FzfLua.actions.file_sel_to_qf,
          ["alt-Q"] = FzfLua.actions.file_sel_to_ll,
          ["alt-i"] = FzfLua.actions.toggle_ignore,
          ["alt-h"] = FzfLua.actions.toggle_hidden,
          ["alt-f"] = FzfLua.actions.toggle_follow,
        },
        buffers = {
          ["enter"] = FzfLua.actions.file_edit_or_qf,
          ["ctrl-s"] = FzfLua.actions.file_split,
          ["ctrl-v"] = FzfLua.actions.file_vsplit,
          ["ctrl-t"] = FzfLua.actions.file_tabedit,
          ["alt-q"] = FzfLua.actions.file_sel_to_qf,
          ["alt-Q"] = FzfLua.actions.file_sel_to_ll,
          ["alt-i"] = FzfLua.actions.toggle_ignore,
          ["alt-h"] = FzfLua.actions.toggle_hidden,
          ["alt-f"] = FzfLua.actions.toggle_follow,
        },
      },
    })
  end,
}
