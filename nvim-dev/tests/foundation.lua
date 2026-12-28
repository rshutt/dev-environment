-- Integration assertions run after a real startup, inside a disposable checkout.
local report = { checks = {} }
local function check(name, condition)
  assert(condition, name)
  report.checks[#report.checks + 1] = name
end

local function exercise()
  check("Neovim 0.13+", vim.fn.has("nvim-0.13") == 1)
  check("Space leader", vim.g.mapleader == " ")
  check("core numbering and indentation", vim.o.number and vim.o.relativenumber and vim.o.expandtab and vim.o.shiftwidth == 2)
  check("search and splits", vim.o.ignorecase and vim.o.smartcase and vim.o.splitright and vim.o.splitbelow)
  check("clipboard preference retained", vim.o.clipboard:find("unnamedplus", 1, true) ~= nil)
  check("no swapfiles", not vim.o.swapfile)
  check("Lazy UI command", vim.fn.exists(":Lazy") == 2)
  check("OneDark loaded", vim.g.colors_name == "onedark")

  local lazy = require("lazy.core.config")
  local names = vim.tbl_keys(lazy.plugins)
  table.sort(names)
  local locked = vim.json.decode(table.concat(vim.fn.readfile(vim.fn.stdpath("config") .. "/lazy-lock.json"), "\n"))
  local expected = vim.tbl_keys(locked)
  table.sort(expected)
  check("only locked candidate packages", vim.deep_equal(names, expected))
  check("theme uses startup loading", lazy.plugins["onedark.nvim"].lazy == false and lazy.plugins["onedark.nvim"]._.loaded ~= nil)
  check("no background update checks", not lazy.options.checker.enabled)
  check("no project specs or tool provisioning", not lazy.options.local_spec and not lazy.options.rocks.enabled and not lazy.options.pkg.enabled)

  for _, key in ipairs({ " nh", " +", " -", " sv", " sh", " se", " sx", " to", " tx", " tn", " tp", " tf", " d", "[d", "]d" }) do
    check("mapping " .. key, vim.fn.maparg(key, "n") ~= "")
  end
  check("insert jk", vim.fn.maparg("jk", "i") ~= "")
  check("terminal escape", vim.fn.maparg("<Esc><Esc>", "t") ~= "")

  local root = vim.fn.stdpath("config")
  local fixtures = vim.fs.joinpath(root, ".profile", "fixtures")
  vim.fn.mkdir(fixtures, "p")
  local samples = { ["main.tf"] = "terraform", ["test.sh"] = "sh", ["main.py"] = "python", ["main.go"] = "go", ["values.yaml"] = "yaml" }
  for name, ft in pairs(samples) do
    local file = vim.fs.joinpath(fixtures, name)
    vim.fn.writefile(name == "main.tf" and { "terraform {}" } or { "" }, file)
    vim.api.nvim_cmd({ cmd = "edit", args = { file }, magic = { file = false } }, {})
    check("filetype " .. name, vim.bo.filetype == ft)
  end

  local file = vim.fs.joinpath(fixtures, "buffer with spaces | literal.txt")
  vim.fn.writefile({ "text to yank", "unchanged content" }, file)
  vim.api.nvim_cmd({ cmd = "edit", args = { file }, magic = { file = false } }, {})
  local original = vim.api.nvim_get_current_buf()
  local function keys(input)
    vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(input, true, false, true), "xt", false)
  end
  keys(" sv")
  check("split mapping behavior", #vim.api.nvim_list_wins() == 2)
  keys(" sx")
  check("close mapping behavior", #vim.api.nvim_list_wins() == 1)
  keys(" tf")
  check("tab current file handles spaces and command characters", #vim.api.nvim_list_tabpages() == 2 and vim.api.nvim_get_current_buf() == original)
  keys(" tx")
  check("close tab mapping behavior", #vim.api.nvim_list_tabpages() == 1)

  -- Exercise the native yank event without changing the user's system clipboard.
  vim.opt.clipboard = ""
  local deprecations = {}
  local deprecate = vim.deprecate
  vim.deprecate = function(name, ...)
    deprecations[#deprecations + 1] = name
    return deprecate(name, ...)
  end
  local highlights = 0
  local hl_op = vim.hl.hl_op
  vim.hl.hl_op = function(...)
    highlights = highlights + 1
    return hl_op(...)
  end
  vim.cmd("normal! ggyy")
  vim.hl.hl_op, vim.deprecate = hl_op, deprecate
  check("yank invokes native highlight", highlights == 1)
  check("no yank deprecations", #deprecations == 0)
  check("yank content", vim.fn.getreg('"') == "text to yank\n")
  require("core.autocmds").setup()
  check("autocmd setup does not duplicate hooks", #vim.api.nvim_get_autocmds({ group = "EditorCore", event = "TextYankPost" }) == 1)
  check("no content changed", vim.deep_equal(vim.api.nvim_buf_get_lines(0, 0, -1, true), { "text to yank", "unchanged content" }))
  local allowed_servers = {}
  for _, spec in ipairs(require("languages").servers()) do allowed_servers[spec.server] = true end
  for _, client in ipairs(vim.lsp.get_clients()) do
    check("only explicitly configured server starts: " .. client.name, allowed_servers[client.name])
  end
  check("one formatting coordinator", #vim.api.nvim_get_autocmds({ event = "BufWritePre", group = "Conform" }) == 1)
  check("no startup errors", vim.v.errmsg == "")
  -- Lazy intentionally does not open its dashboard in a headless process.
  -- The management window is exercised separately with a real terminal UI.
  report.ui_verified = false

  report.stdpaths = {}
  for _, kind in ipairs({ "config", "data", "state", "cache" }) do report.stdpaths[kind] = vim.fn.stdpath(kind) end
  report.plugins = names
end

local ok, err = xpcall(exercise, debug.traceback)
report.ok = ok
if not ok then report.error = err end
vim.fn.writefile({ vim.json.encode(report) }, assert(vim.env.FOUNDATION_REPORT))
