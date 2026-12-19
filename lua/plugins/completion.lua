return {
  {
    "hrsh7th/nvim-cmp",
    lazy = false,
    dependencies = {
      {
        "windwp/nvim-autopairs",
        opts = {
          check_ts = true,
          ts_config = { lua = { "string" }, javascript = { "template_string" }, java = false },
        },
      },
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-path",
      {
        "L3MON4D3/LuaSnip",
        version = "v2.*",
        submodules = false,
        dependencies = { "rafamadriz/friendly-snippets" },
        -- Basic expansion/jumping needs no compiler. Regex transformations
        -- can be enabled explicitly with :CompletionBuildRegex.
      },
      "saadparwaiz1/cmp_luasnip",
      "onsails/lspkind.nvim",
    },
    config = function()
      require("config.completion").setup()
    end,
  },
}
