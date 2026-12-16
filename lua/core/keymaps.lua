local M = {}

function M.setup()
  local map = vim.keymap.set
  map("i", "jk", "<Esc>", { desc = "Exit insert mode with jk" })
  map("n", "<leader>nh", "<cmd>nohlsearch<CR>", { desc = "Clear search highlights" })
  map("n", "<leader>+", "<C-a>", { desc = "Increment number" })
  map("n", "<leader>-", "<C-x>", { desc = "Decrement number" })

  map("n", "<leader>sv", "<C-w>v", { desc = "Split window vertically" })
  map("n", "<leader>sh", "<C-w>s", { desc = "Split window horizontally" })
  map("n", "<leader>se", "<C-w>=", { desc = "Make splits equal size" })
  map("n", "<leader>sx", "<cmd>close<CR>", { desc = "Close current split" })

  map("n", "<leader>to", "<cmd>tabnew<CR>", { desc = "Open new tab" })
  map("n", "<leader>tx", "<cmd>tabclose<CR>", { desc = "Close current tab" })
  map("n", "<leader>tn", "<cmd>tabnext<CR>", { desc = "Go to next tab" })
  map("n", "<leader>tp", "<cmd>tabprevious<CR>", { desc = "Go to previous tab" })
  map("n", "<leader>tf", function()
    local name = vim.api.nvim_buf_get_name(0)
    -- Structured arguments keep spaces and command characters in filenames literal.
    vim.api.nvim_cmd({ cmd = "tabnew", args = name ~= "" and { name } or {}, magic = { file = false } }, {})
  end, { desc = "Open current buffer in new tab" })

  map("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })
end

return M
