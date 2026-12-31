local plain = require("config.appearance").plain_fonts

local M = {}

function M.setup()
  local updates = require("lazy.status")
  require("lualine").setup({
    options = {
      theme = "onedark", icons_enabled = not plain,
      component_separators = plain and "|" or nil, section_separators = plain and "" or nil,
    },
    sections = {
      lualine_x = {
        { updates.updates, cond = updates.has_updates, color = { fg = "#ff9e64" } },
        { "encoding" },
        { "fileformat", symbols = plain and { unix = "unix", dos = "dos", mac = "mac" } or nil },
        { "filetype" },
      },
    },
  })
  -- Lualine owns the mode display once setup succeeds. The core indicator
  -- stays available if plugins cannot be installed or initialized.
  vim.opt.showmode = false
end

return M
