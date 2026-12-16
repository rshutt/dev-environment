local M = {}

function M.setup()
  local updates = require("lazy.status")
  require("lualine").setup({
    options = { theme = "onedark" },
    sections = {
      lualine_x = {
        { updates.updates, cond = updates.has_updates, color = { fg = "#ff9e64" } },
        { "encoding" },
        { "fileformat" },
        { "filetype" },
      },
    },
  })
  -- Lualine owns the mode display once setup succeeds. The core indicator
  -- stays available if plugins cannot be installed or initialized.
  vim.opt.showmode = false
end

return M
