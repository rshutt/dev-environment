local plain = require("config.appearance").plain_fonts

local M = { native_sorter = false }

function M.build_sorter(path)
  if vim.fn.executable("make") ~= 1 then
    vim.notify("Optional Telescope sorter: make is unavailable; using the Lua sorter.", vim.log.levels.WARN)
    return
  end
  local ok, result = pcall(function()
    return vim.system({ "make" }, { cwd = path, text = true }):wait(30000)
  end)
  if not ok or result.code ~= 0 then
    local detail = ok and result.stderr or tostring(result)
    vim.notify("Optional Telescope sorter could not build; using the Lua sorter.\n" .. (detail or ""), vim.log.levels.WARN)
  end
end

local function with_ripgrep(callback)
  return function()
    if vim.fn.executable("rg") ~= 1 then
      vim.notify("This search needs ripgrep (rg) on PATH. File and buffer pickers still work.", vim.log.levels.WARN)
      return
    end
    callback()
  end
end

local function find_files()
  local builtin = require("telescope.builtin")
  if vim.fn.executable("rg") == 0 and vim.fn.executable("fd") == 0 and vim.fn.executable("fdfind") == 0
      and vim.fn.executable("git") == 1 and vim.fs.root(vim.fn.getcwd(), ".git") then
    -- Preserve ignored-file behavior in a Git project even without optional
    -- fast finders. Elsewhere Telescope can use the system find command.
    builtin.find_files({ find_command = { "git", "-c", "core.quotePath=false", "ls-files", "--cached", "--others", "--exclude-standard" } })
  else
    builtin.find_files()
  end
end

function M.setup()
  local telescope = require("telescope")
  local actions = require("telescope.actions")
  telescope.setup({
    defaults = {
      previewer = true,
      prompt_prefix = plain and "> " or nil, selection_caret = plain and "> " or nil,
      entry_prefix = plain and "  " or nil, multi_icon = plain and "+" or nil,
      layout_config = { preview_cutoff = 10 },
      path_display = { "smart" },
      mappings = {
        i = {
          ["<C-k>"] = actions.move_selection_previous,
          ["<C-j>"] = actions.move_selection_next,
          ["<C-q>"] = actions.send_selected_to_qflist + actions.open_qflist,
        },
      },
    },
  })
  -- A missing compiler or binary must not prevent any of the regular pickers.
  M.native_sorter = pcall(telescope.load_extension, "fzf")
  telescope.load_extension("nerdy")

  local builtin = require("telescope.builtin")
  local map = vim.keymap.set
  map("n", "<leader>ff", find_files, { desc = "Fuzzy find files in cwd" })
  map("n", "<leader>fr", builtin.oldfiles, { desc = "Fuzzy find recent files" })
  map("n", "<leader>fs", with_ripgrep(builtin.live_grep), { desc = "Search text in cwd" })
  map("n", "<leader>fc", with_ripgrep(builtin.grep_string), { desc = "Find string under cursor" })
  map("n", "<leader>fh", builtin.help_tags, { desc = "Fuzzy find help tags" })
  map("n", "<leader>fb", builtin.buffers, { desc = "Fuzzy find open buffers" })
  map("n", "<leader>ft", with_ripgrep(function() vim.cmd("TodoTelescope") end), { desc = "Find TODO comments" })
  map("n", "<leader>fn", telescope.extensions.nerdy.nerdy, { desc = "Find Nerd Font glyphs" })
  map("n", "<leader>D", function() builtin.diagnostics({ bufnr = 0 }) end, { desc = "Show buffer diagnostics" })
  map("n", "]t", require("todo-comments").jump_next, { desc = "Next TODO comment" })
  map("n", "[t", require("todo-comments").jump_prev, { desc = "Previous TODO comment" })

  local group = vim.api.nvim_create_augroup("PickerLspNavigation", { clear = true })
  vim.api.nvim_create_autocmd("LspAttach", {
    group = group,
    desc = "Preserve Telescope LSP navigation keys",
    callback = function(event)
      map("n", "gR", builtin.lsp_references, { buffer = event.buf, desc = "Show LSP references" })
      map("n", "gi", builtin.lsp_implementations, { buffer = event.buf, desc = "Show LSP implementations" })
      map("n", "gt", builtin.lsp_type_definitions, { buffer = event.buf, desc = "Show LSP type definitions" })
    end,
  })
end

return M
