return {
  {
    "slugbyte/lackluster.nvim",
    -- lazy = false,
    priority = 1000,
    colorscheme = "lackluster",
    config = function()
      vim.cmd.colorscheme("lackluster")
    end,
  },
  {
    "rose-pine/neovim",
    -- lazy = false,
    colorscheme = {
      "rose-pine",
      "rose-pine-moon",
      "rose-pine-main",
      "rose-pine-dawn",
    },
    config = function()
      vim.cmd("colorscheme rose-pine-dawn")
      -- vim.cmd("colorscheme rose-pine-main")
      -- vim.cmd("colorscheme rose-pine-moon")
      -- vim.cmd("colorscheme rose-pine-dawn")
    end,
  },
  {
    "bluz71/vim-moonfly-colors",
    -- lazy = false,
    priority = 1000,
    colorscheme = "moonfly",
    config = function()
      vim.g.moonflyTransparent = true
      vim.g.moonflyVirtualTextColor = true
      vim.cmd([[colorscheme moonfly]])
    end,
  },
  {
    "folke/tokyonight.nvim",
    priority = 1000,
    -- lazy = false,
    colorscheme = {
      "tokyonight",
      "tokyonight-day",
      "tokyonight-storm",
      "tokyonight-night",
      "tokyonight-moon",
    },
    config = function()
      ---@diagnostic disable-next-line: missing-fields
      require("tokyonight").setup({
        transparent = true,
      })
      vim.cmd.colorscheme("tokyonight-night")
    end,
  },
  {
    "BrokenSunny/paradox.nvim",
    priority = 1000,
    lazy = false,
    colorscheme = "paradox",
    config = function()
      require("paradox").setup({
        after_load = function()
          local colors = require("paradox").get_colors()
          local r_h, _ = require("paradox.utils").hex_to_hsl(colors.names.red)
          local y_h, _ = require("paradox.utils").hex_to_hsl(colors.names.yellow_green)
          local _, s, l = require("paradox.utils").hex_to_hsl(colors.names.bg)
          s = math.max(15, s)
          local error = require("paradox.utils").hsl_to_hex(r_h, s, l)
          local warn = require("paradox.utils").hsl_to_hex(y_h, s, l)
          vim.api.nvim_set_hl(0, "DiagnosticLineError", { bg = error })
          vim.api.nvim_set_hl(0, "DiagnosticNumberError", { fg = colors.names.red, bg = error })
          vim.api.nvim_set_hl(0, "DiagnosticLineWarn", { bg = warn })
          vim.api.nvim_set_hl(0, "DiagnosticNumberWarn", { fg = colors.names.yellow_green, bg = warn })
          vim.api.nvim_set_hl(0, "TabLineSelModified", { fg = colors.names.yellow_green })
          local blink_cmp_hls = {
            "BlinkCmpKindFunction",
            "BlinkCmpKindField",
            "BlinkCmpKindValue",
            "BlinkCmpKindEnum",
            "BlinkCmpKindEnumMember",
            "BlinkCmpKindProperty",
            "BlinkCmpKindVariable",
            "BlinkCmpKindSnippet",
            "BlinkCmpKindText",
            "BlinkCmpKindClass",
            "BlinkCmpKindMethod",
            "BlinkCmpKindKeyword",
            "BlinkCmpKindConstant",
            "BlinkCmpKindFolder",
            "BlinkCmpKindFile",
            "BlinkCmpKindModule",
            "BlinkCmpKindInterface",
          }
          for _, group in ipairs(blink_cmp_hls) do
            local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
            vim.api.nvim_set_hl(0, group .. "Block", { fg = hl.bg })
            vim.api.nvim_set_hl(0, group .. "Selected", { bg = hl.bg, fg = hl.fg, reverse = true })
            -- vim.api.nvim_set_hl(0, group .. "BlockSelected", { bg = hl.bg, fg = hl.bg, reverse = true })
            vim.api.nvim_set_hl(0, group .. "Source", { fg = hl.bg, bold = true })
          end
          local BlinkCmpMenu = vim.api.nvim_get_hl(0, { name = "BlinkCmpMenu", link = false })
          vim.api.nvim_set_hl(0, "BlinkCmpMenuBackground", { fg = BlinkCmpMenu.bg, bg = BlinkCmpMenu.bg })
          -- local normal_hl = vim.api.nvim_get_hl(0, {
          --   name = "Normal",
          -- })
          -- vim.api.nvim_create_autocmd({ "UIEnter" }, {
          --   callback = function()
          --     vim.api.nvim_ui_send(("\27]21;cursor=#%06X;cursor_text=#%06X\27\\"):format(normal_hl.fg, normal_hl.bg))
          --   end,
          -- })
          --
          -- vim.api.nvim_create_autocmd({ "TermEnter", "TermChanged", "TermLeave" }, {
          --   callback = function()
          --     vim.schedule(function()
          --       vim.api.nvim_ui_send(("\27]21;cursor=#%06X;cursor_text=#%06X\27\\"):format(normal_hl.fg, normal_hl.bg))
          --     end)
          --   end,
          -- })
          -- vim.api.nvim_create_autocmd({ "VimLeavePre", "VimSuspend" }, {
          --   callback = function()
          --     vim.api.nvim_ui_send("\27]112\27\\")
          --   end,
          -- })
          -- vim.api.nvim_set_hl(0, "Normal", { bg = "NONE", fg = colors.names.fg })
        end,
      })
      -- require("paradox.utils").set_surface_hsl(230, 30)
      -- require("paradox.utils").set_surface_hsl(40, 15)
      require("paradox.utils").set_surface_hsl(230, 10)
      -- require("paradox.utils").set_surface_hsl(50, 10)
      -- require("paradox.utils").set_hue_hsl(50, 70)
      -- require("paradox.utils").set_surface_hsl(170, 10)
      -- require("paradox.utils").offset_hue_hsl(30, 20)
      local time = tonumber(os.date("%H"))
      if time >= 16 or time < 7 then
        vim.o.background = "dark"
      else
        vim.o.background = "light"
      end
      vim.cmd([[colorscheme paradox]])
    end,
  },
  {
    "rebelot/kanagawa.nvim",
    colorscheme = { "kanagawa-wave", "kanagawa-dragon", "kanagawa-lotus" },
    config = function()
      require("kanagawa").setup()
      vim.cmd([[colorscheme kanagawa-wave]])
    end,
  },
  {
    "AlexvZyl/nordic.nvim",
    priority = 1000,
    -- lazy = false,
    colorscheme = "nordic",
    config = function()
      ---@diagnostic disable-next-line: missing-parameter
      require("nordic").load()
    end,
  },
  {
    "theniceboy/nvim-deus",
    colorscheme = "deus",
  },
  {
    "ellisonleao/gruvbox.nvim",
    priority = 1000,
    colorscheme = "gruvbox",
    config = function()
      require("gruvbox").setup({})
      vim.cmd("colorscheme gruvbox")
    end,
  },
  {
    "sainnhe/everforest",
    -- priority = 1000,
    colorscheme = "everforest",
    config = function()
      vim.g.everforest_enable_italic = true
      vim.o.background = "dark"
      vim.cmd.colorscheme("everforest")
    end,
  },
  {
    "Iron-E/nvim-highlite",
    -- lazy = false,
    colorscheme = {
      "highlite",
      "highlite-ayu",
      "highlite-everforest",
      "highlite-gruvbox",
      "highlite-gruvbox-material",
      "highlite-iceberg",
      "highlite-molokai",
      "highlite-papercolor",
    },
    config = function()
      require("highlite").setup({ generator = { plugins = { vim = false }, syntax = false } })
      vim.cmd("colorscheme highlite-everforest")
    end,
    -- version = "^4.0.0",
  },
  {
    "olimorris/onedarkpro.nvim",
    priority = 1000, -- Ensure it loads first
    colorscheme = {
      "onedark",
      "onelight",
      "onedark_vivid",
      "onedark_dark",
      "vaporwave",
    },
  },
  {
    "vague-theme/vague.nvim",
    priority = 1000, -- make sure to load this before all the other plugins
    colorscheme = "vague",
    config = function()
      require("vague").setup({
        -- optional configuration here
      })
      vim.cmd("colorscheme vague")
    end,
  },
  {
    "shaunsingh/nord.nvim",
    -- lazy = false,
    colorscheme = "nord",
    config = function()
      require("nord")
      vim.cmd([[colorscheme nord]])
    end,
  },
  -- {
  --   "rmehri01/onenord.nvim",
  --   priority = 1000,
  --   -- lazy = true,
  --   colorscheme = "onenord",
  --   config = function()
  --     require("onenord").setup()
  --     vim.cmd("colorscheme onenord")
  --   end,
  -- },
  {
    "rktjmp/lush.nvim",
    lazy = true,
    -- if you wish to use your own colorscheme:
    -- { dir = '/absolute/path/to/colorscheme', lazy = true },
  },
}
