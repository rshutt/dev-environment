return {
  { "windwp/nvim-ts-autotag", opts = {} },
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    -- Parser downloads/builds are explicit; never run TSUpdate on startup.
    config = function() require("config.syntax").setup() end,
  },
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "main",
    lazy = false,
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    config = function() require("config.textobjects").setup() end,
  },
}
