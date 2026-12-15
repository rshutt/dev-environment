local M = {}

function M.setup()
  local group = vim.api.nvim_create_augroup("EditorCore", { clear = true })
  vim.api.nvim_create_autocmd("TextYankPost", {
    group = group,
    desc = "Highlight yanked text",
    callback = function()
      vim.hl.hl_op()
    end,
  })

  local function highlights()
    vim.api.nvim_set_hl(0, "ColorColumn", { bg = "#31353f" })
    vim.api.nvim_set_hl(0, "CursorLine", { underline = true })
  end
  vim.api.nvim_create_autocmd("ColorScheme", {
    group = group,
    desc = "Preserve familiar cursor and column highlights",
    callback = highlights,
  })
  highlights()
end

return M
