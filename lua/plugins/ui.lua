return {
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
}
