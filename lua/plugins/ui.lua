return {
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
      options = { mode = "tabs", separator_style = "slant", offsets = { { filetype = "NvimTree" } } },
    },
  },
  {
    "folke/which-key.nvim",
    init = function()
      vim.o.timeout = true
      vim.o.timeoutlen = 500
    end,
    opts = {},
  },
  {
    "folke/trouble.nvim",
    cmd = "Trouble",
    opts = { auto_preview = false },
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
    opts = { indent = { char = "┊" } },
  },
}
