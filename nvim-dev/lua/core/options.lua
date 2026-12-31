local plain = require("config.appearance").plain_fonts

local M = {}

function M.setup()
  local opt = vim.opt
  vim.g.netrw_liststyle = 3

  opt.number = true
  opt.relativenumber = true
  opt.tabstop = 2
  opt.shiftwidth = 2
  opt.expandtab = true
  opt.autoindent = true
  opt.wrap = false
  opt.ignorecase = true
  opt.smartcase = true
  opt.termguicolors = true
  opt.background = "dark"
  opt.signcolumn = "yes"
  opt.backspace = { "indent", "eol", "start" }
  opt.clipboard:append("unnamedplus")
  opt.splitright = true
  opt.splitbelow = true
  opt.swapfile = false
  opt.cmdheight = 2
  opt.list = true
  opt.listchars = plain and { tab = "> ", trail = ".", nbsp = "_" }
    or { tab = "» ", trail = "·", nbsp = "␣" }
  opt.colorcolumn = "80"
  opt.cursorline = true

  -- Keep a fallback mode indicator; successful statusline setup disables it.
  opt.showmode = true
end

return M
