local plain = require("config.appearance").plain_fonts

return {
  {
    "lewis6991/gitsigns.nvim",
    lazy = false,
    opts = {
      signs = plain and {
        add = { text = "+" }, change = { text = "~" }, delete = { text = "_" },
        topdelete = { text = "^" }, changedelete = { text = "~" }, untracked = { text = "?" },
      } or nil,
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
