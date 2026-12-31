local plain = require("config.appearance").plain_fonts

local M = {}

function M.setup()
  local config = vim.fn.stdpath("config")
  require("nvim-tree").setup({
    disable_netrw = true,
    hijack_netrw = false, -- Already disabled before startup; no netrw augroup to clear.
    view = { width = 35, number = false, relativenumber = false },
    renderer = plain and {
      indent_markers = {
        enable = true,
        icons = { corner = "+", edge = "|", item = "|", bottom = "-", none = " " },
      },
      icons = {
        web_devicons = { file = { enable = false }, folder = { enable = false } },
        show = { file = false, folder = false },
        symlink_arrow = " -> ",
        glyphs = {
          bookmark = "B", modified = "*", hidden = ".",
          folder = { arrow_closed = ">", arrow_open = "v" },
          git = { unstaged = "M", staged = "+", unmerged = "U", renamed = "R", untracked = "?", deleted = "D", ignored = "!" },
        },
      },
    } or {
      indent_markers = { enable = true },
      icons = { glyphs = { folder = { arrow_closed = "", arrow_open = "" } } },
    },
    actions = { open_file = { window_picker = { enable = false } } },
    filters = {
      git_ignored = false,
      custom = function(path)
        return vim.fs.basename(path) == ".DS_Store"
          or path == vim.fs.joinpath(config, ".profile")
          or path == vim.fs.joinpath(config, ".audit-work")
      end,
    },
  })

  local map = vim.keymap.set
  map("n", "<leader>ee", "<cmd>NvimTreeToggle<CR>", { desc = "Toggle file explorer" })
  map("n", "<leader>ef", "<cmd>NvimTreeFindFileToggle<CR>", { desc = "Toggle explorer on current file" })
  map("n", "<leader>ec", "<cmd>NvimTreeCollapse<CR>", { desc = "Collapse file explorer" })
  map("n", "<leader>er", "<cmd>NvimTreeRefresh<CR>", { desc = "Refresh file explorer" })
end

return M
