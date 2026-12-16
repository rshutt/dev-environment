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
}
