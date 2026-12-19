return {
  { "kylechui/nvim-surround", version = "*", opts = {} },
  {
    "gbprod/substitute.nvim",
    config = function()
      local substitute = require("substitute")
      substitute.setup()
      vim.keymap.set("n", "s", substitute.operator, { desc = "Substitute with motion" })
      vim.keymap.set("n", "ss", substitute.line, { desc = "Substitute line" })
      vim.keymap.set("n", "S", substitute.eol, { desc = "Substitute to end of line" })
      vim.keymap.set("x", "s", substitute.visual, { desc = "Substitute selection" })
    end,
  },
  {
    "numToStr/Comment.nvim",
    dependencies = { "JoosepAlviste/nvim-ts-context-commentstring" },
    config = function()
      require("ts_context_commentstring").setup({ enable_autocmd = false })
      require("Comment").setup({
        pre_hook = require("ts_context_commentstring.integrations.comment_nvim").create_pre_hook(),
      })
    end,
  },
}
