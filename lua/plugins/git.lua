return {
  {
    "lewis6991/gitsigns.nvim",
    lazy = false,
    opts = {
      on_attach = function(bufnr)
        require("config.git").attach_hunks(bufnr)
      end,
    },
  },
  {
    "tpope/vim-fugitive",
    lazy = false,
    config = function()
      require("config.git").setup_fugitive()
    end,
  },
  {
    "kdheepak/lazygit.nvim",
    lazy = false,
    config = function()
      require("config.git").setup_lazygit()
    end,
  },
}
