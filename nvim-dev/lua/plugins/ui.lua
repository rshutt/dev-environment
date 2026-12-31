local plain = require("config.appearance").plain_fonts

return {
  {
    "nvim-tree/nvim-web-devicons",
    config = function()
      if not plain then return end
      local devicons = require("nvim-web-devicons")
      devicons.setup()
      local icons = vim.deepcopy(devicons.get_icons())
      for _, icon in pairs(icons) do icon.icon = "" end
      devicons.set_icon(icons)
      devicons.set_default_icon("", "#aab2bf", "145")
    end,
  },
  {
    "szw/vim-maximizer",
    keys = {
      { "<leader>sm", "<cmd>MaximizerToggle<CR>", desc = "Maximize or restore split" },
    },
  },
  {
    "rmagatti/auto-session",
    config = function()
      local root = vim.fs.joinpath(vim.fn.stdpath("data"), "sessions")
      require("config.profile").assert_inside(root)
      require("auto-session").setup({
        root_dir = root,
        auto_restore = false,
        bypass_save_filetypes = { "alpha" },
        suppressed_dirs = { "~/", "~/Dev/", "~/Downloads", "~/Documents", "~/Desktop" },
      })
      vim.keymap.set("n", "<leader>wr", "<cmd>AutoSession restore<CR>", { desc = "Restore session for cwd" })
      vim.keymap.set("n", "<leader>ws", "<cmd>AutoSession save<CR>", { desc = "Save session for cwd" })
    end,
  },
  {
    "goolord/alpha-nvim",
    event = "VimEnter",
    config = function()
      local dashboard = require("alpha.themes.dashboard")
      dashboard.section.header.val = { "Neovim" }
      dashboard.section.buttons.val = {
        dashboard.button("e", "New file", "<cmd>enew<CR>"),
        dashboard.button("SPC ee", "Toggle file explorer", "<cmd>NvimTreeToggle<CR>"),
        dashboard.button("SPC ff", "Find file", "<cmd>Telescope find_files<CR>"),
        dashboard.button("SPC fs", "Search text", "<cmd>Telescope live_grep<CR>"),
        dashboard.button("SPC wr", "Restore session for cwd", "<cmd>AutoSession restore<CR>"),
        dashboard.button("q", "Quit", "<cmd>qa<CR>"),
      }
      require("alpha").setup(dashboard.opts)
    end,
  },
  {
    "navarasu/onedark.nvim",
    branch = "master",
    lazy = false,
    priority = 1000,
    opts = { style = "dark", transparent = false },
    config = function(_, opts)
      require("onedark").setup(opts)
      vim.cmd.colorscheme("onedark")
    end,
  },
  {
    "nvim-lualine/lualine.nvim",
    lazy = false,
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      require("config.statusline").setup()
    end,
  },
  {
    "akinsho/bufferline.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {
      options = plain and {
        mode = "tabs", separator_style = { "|", "|" },
        show_buffer_icons = false, color_icons = false,
        buffer_close_icon = "x", close_icon = "x", modified_icon = "*",
        left_trunc_marker = "<", right_trunc_marker = ">",
        indicator = { style = "icon", icon = ">" },
        offsets = { { filetype = "NvimTree" } },
      } or { mode = "tabs", separator_style = "slant", offsets = { { filetype = "NvimTree" } } },
    },
  },
  {
    "folke/which-key.nvim",
    init = function()
      vim.o.timeout = true
      vim.o.timeoutlen = 500
    end,
    opts = function()
      if not plain then return {} end
      local keys = {
        Up = "Up ", Down = "Down ", Left = "Left ", Right = "Right ",
        C = "Ctrl+", M = "Alt+", D = "Super+", S = "Shift+",
        CR = "Enter ", Esc = "Esc ", NL = "Enter ", BS = "Backspace ",
        Space = "Space ", Tab = "Tab ", ScrollWheelDown = "WheelDown ", ScrollWheelUp = "WheelUp ",
      }
      for number = 1, 12 do keys["F" .. number] = "F" .. number end
      return { icons = { mappings = false, keys = keys, breadcrumb = ">", separator = "->", ellipsis = "..." } }
    end,
  },
  {
    "folke/trouble.nvim",
    cmd = "Trouble",
    opts = function()
      if not plain then return { auto_preview = false } end
      local kinds = {}
      for _, name in ipairs(vim.lsp.protocol.SymbolKind) do kinds[name] = name .. " " end
      return {
        auto_preview = false,
        formatters = { file_icon = function() return { text = "" } end },
        icons = {
          kinds = kinds, folder_closed = "> ", folder_open = "v ",
          indent = { top = "| ", middle = "+-", last = "+-", fold_open = "v ", fold_closed = "> ", ws = "  " },
        },
      }
    end,
    keys = {
      { "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", desc = "Diagnostics (Trouble)" },
      { "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", desc = "Buffer Diagnostics (Trouble)" },
      { "<leader>cs", "<cmd>Trouble symbols toggle focus=false<cr>", desc = "Symbols (Trouble)" },
      { "<leader>cl", "<cmd>Trouble lsp toggle focus=false win.position=right<cr>", desc = "LSP references and definitions (Trouble)" },
      { "<leader>xL", "<cmd>Trouble loclist toggle<cr>", desc = "Location List (Trouble)" },
      { "<leader>xQ", "<cmd>Trouble qflist toggle<cr>", desc = "Quickfix List (Trouble)" },
    },
  },
  {
    "lukas-reineke/indent-blankline.nvim",
    main = "ibl",
    opts = { indent = { char = plain and "|" or "┊" } },
  },
}
