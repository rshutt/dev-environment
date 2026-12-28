return {
  {
    "mason-org/mason.nvim",
    lazy = false,
    config = function() require("config.tools").setup() end,
  },
  { "stevearc/conform.nvim", lazy = false },
  { "mfussenegger/nvim-lint", lazy = false },
  {
    "neovim/nvim-lspconfig",
    lazy = false,
    dependencies = { "mason-org/mason.nvim", "stevearc/conform.nvim", "mfussenegger/nvim-lint", "hrsh7th/cmp-nvim-lsp" },
    config = function()
      require("config.language_files").setup()
      require("config.formatting").setup()
      require("config.linting").setup()
      require("config.lsp").setup()
    end,
  },
}
