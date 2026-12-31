local plain = require("config.appearance").plain_fonts

local M = {}

function M.setup()
  local severity = vim.diagnostic.severity
  vim.diagnostic.config({
    signs = {
      text = {
        [severity.ERROR] = plain and "E" or " ",
        [severity.WARN] = plain and "W" or " ",
        [severity.HINT] = plain and "H" or "󰠠 ",
        [severity.INFO] = plain and "I" or " ",
      },
    },
  })

  -- Diagnostic navigation also works for non-LSP producers such as nvim-lint.
  vim.keymap.set("n", "<leader>d", vim.diagnostic.open_float, { desc = "Show line diagnostics" })
  vim.keymap.set("n", "[d", function()
    vim.diagnostic.jump({ count = -1, float = true })
  end, { desc = "Go to previous diagnostic" })
  vim.keymap.set("n", "]d", function()
    vim.diagnostic.jump({ count = 1, float = true })
  end, { desc = "Go to next diagnostic" })
end

return M
