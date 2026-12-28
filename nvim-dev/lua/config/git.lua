local M = {}

function M.attach_hunks(bufnr)
  local gs = require("gitsigns")
  local function map(mode, lhs, rhs, desc)
    vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
  end
  map("n", "]h", function() gs.nav_hunk("next") end, "Next hunk")
  map("n", "[h", function() gs.nav_hunk("prev") end, "Previous hunk")
  map("n", "<leader>hs", gs.stage_hunk, "Stage hunk")
  map("n", "<leader>hr", gs.reset_hunk, "Reset hunk")
  map("v", "<leader>hs", function()
    gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
  end, "Stage selected hunk lines")
  map("v", "<leader>hr", function()
    gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
  end, "Reset selected hunk lines")
  map("n", "<leader>hS", gs.stage_buffer, "Stage buffer")
  map("n", "<leader>hR", gs.reset_buffer, "Reset buffer")
  -- Preserve last-stage undo semantics, which differ from toggling at the cursor.
  map("n", "<leader>hu", gs.undo_stage_hunk, "Undo last staged hunk")
  map("n", "<leader>hp", gs.preview_hunk, "Preview hunk")
  map("n", "<leader>hb", function() gs.blame_line({ full = true }) end, "Blame line")
  map("n", "<leader>hB", gs.toggle_current_line_blame, "Toggle line blame")
  map("n", "<leader>hd", gs.diffthis, "Diff against index")
  map("n", "<leader>hD", function() gs.diffthis("~") end, "Diff against previous revision")
  map({ "o", "x" }, "ih", gs.select_hunk, "Git hunk text object")
end

function M.setup_fugitive()
  local map = vim.keymap.set
  map("n", "<leader>gd", "<cmd>Gvdiffsplit!<CR><C-w><Up>", { desc = "Git diff vertical split" })
  map("n", "gdh", "<cmd>diffget //2<CR>]c", { desc = "Accept merge side 2 and go to next conflict" })
  map("n", "gdl", "<cmd>diffget //3<CR>]c", { desc = "Accept merge side 3 and go to next conflict" })
  map("n", "<leader>gr", "<cmd>Git rebase --continue<CR>", { desc = "Continue Git rebase" })
  map("n", "<leader>gw", "<cmd>Gw!<CR>", { desc = "Git write and stage current file" })
  map("n", "<leader>gs", "<cmd>Git<CR><cmd>10wincmd _<CR>", { desc = "Git status" })
end

function M.setup_lazygit()
  -- LazyGit gets its own development config; opening it must not create or
  -- rewrite the user's regular LazyGit configuration.
  vim.g.lazygit_use_custom_config_file_path = 1
  vim.g.lazygit_config_file_path = vim.fs.joinpath(vim.fn.stdpath("state"), "lazygit", "config.yml")
  vim.g.lazygit_floating_window_use_plenary = 0
  vim.keymap.set("n", "<leader>lg", function()
    if vim.fn.executable("lazygit") ~= 1 then
      vim.notify("LazyGit is optional and is not on PATH. Install it explicitly to use Space-lg; Fugitive and hunks are available.", vim.log.levels.WARN)
      return
    end
    local path = vim.g.lazygit_config_file_path
    vim.fn.mkdir(vim.fs.dirname(path), "p")
    if vim.fn.filereadable(path) == 0 then vim.fn.writefile({ "{}" }, path) end
    -- LazyGit can also write state beside a legacy config file. Its CONFIG_DIR
    -- override covers that state as well as config discovery. The plugin queues
    -- jobstart first; restore the parent environment on the following turn.
    local previous = vim.env.CONFIG_DIR
    vim.env.CONFIG_DIR = vim.fs.dirname(path)
    local ok, err = pcall(vim.cmd, "LazyGit")
    vim.schedule(function() vim.env.CONFIG_DIR = previous end)
    if not ok then error(err) end
  end, { desc = "Open LazyGit" })
end

return M
