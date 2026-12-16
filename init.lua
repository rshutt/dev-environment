-- Keep the daily profile and all of its writable paths separate from this build.
local root = vim.fs.dirname(debug.getinfo(1, "S").source:sub(2))
vim.opt.runtimepath:prepend(root)
require("config.profile").check(root)

if vim.fn.has("nvim-0.13") ~= 1 then
  error("This configuration requires Neovim 0.13 or later")
end

-- Leaders must be set before any plugin or keymap is configured.
vim.g.mapleader = " "

require("core.options").setup()
require("core.keymaps").setup()
require("core.autocmds").setup()
require("core.diagnostics").setup()
require("config.lazy").setup()
