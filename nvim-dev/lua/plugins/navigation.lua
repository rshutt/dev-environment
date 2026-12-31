local plain = require("config.appearance").plain_fonts

return {
  {
    "nvim-tree/nvim-tree.lua",
    branch = "master",
    lazy = false,
    dependencies = { "nvim-tree/nvim-web-devicons" },
    init = function()
      vim.g.loaded_netrw = 1
      vim.g.loaded_netrwPlugin = 1
    end,
    config = function()
      require("config.explorer").setup()
    end,
  },
  {
    "nvim-telescope/telescope.nvim",
    branch = "master",
    lazy = false,
    dependencies = {
      { "nvim-lua/plenary.nvim", lazy = false },
      { "nvim-tree/nvim-web-devicons", lazy = false },
      {
        "nvim-telescope/telescope-fzf-native.nvim",
        lazy = false,
        build = function(plugin)
          require("config.pickers").build_sorter(plugin.dir)
        end,
      },
      {
        "folke/todo-comments.nvim",
        lazy = false,
        dependencies = { "nvim-lua/plenary.nvim" },
        opts = plain and {
          keywords = {
            FIX = { icon = "F " }, TODO = { icon = "T " }, HACK = { icon = "H " },
            WARN = { icon = "W " }, PERF = { icon = "P " }, NOTE = { icon = "N " }, TEST = { icon = "t " },
          },
        } or {},
      },
      {
        "2kabhishek/nerdy.nvim",
        lazy = false,
        opts = { picker = "telescope" },
      },
    },
    config = function()
      require("config.pickers").setup()
    end,
  },
  { "christoomey/vim-tmux-navigator", lazy = false },
}
