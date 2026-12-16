local report = { checks = {} }
local function check(name, value)
  assert(value, name)
  report.checks[#report.checks + 1] = name
end
local function keys(input)
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(input, true, false, true), "t", false)
  coroutine.yield(30)
end
local function sample(ft, lines)
  vim.cmd("enew!")
  vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
  vim.bo.filetype = ft
  vim.treesitter.get_parser():parse()
end
local function exercise()
  vim.opt.clipboard = ""
  local syntax = require("config.syntax")
  local has_parsers = vim.env.SYNTAX_INSTALLED == "1"
  local manager = require("lazy.core.config")
  for _, name in ipairs({ "nvim-treesitter", "nvim-treesitter-textobjects" }) do
    check(name .. " startup main branch", manager.plugins[name].branch == "main" and not manager.plugins[name].lazy)
    check(name .. " has no automatic parser build", manager.plugins[name].build == nil)
  end
  check("explicit setup command", vim.fn.exists(":TSSetup") == 2)
  check("no global ftplugin mapping suppression", not vim.g.no_plugin_maps)
  check("missing CLI reported", vim.list_contains(syntax.prerequisites(), "tree-sitter"))
  vim.cmd("TSSetup")
  check("missing prerequisite gives actionable message", vim.fn.execute("messages"):find("Parser setup needs:", 1, true) ~= nil)
  local builtin_maps = { ";", ",", "f", "F", "t", "T" }
  for _, key in ipairs(builtin_maps) do check("repeat mapping " .. key, vim.fn.maparg(key, "n") ~= "") end
  vim.cmd("enew!")
  vim.bo.filetype = "text"
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { "abc x abc x abc" })
  keys("0fx")
  check("builtin character find without parser", vim.fn.col(".") == 5)
  keys(";")
  check("character find repeats forward", vim.fn.col(".") == 11)
  keys(",")
  check("character find reverses", vim.fn.col(".") == 5)
  keys("02fx")
  check("character find honors counts", vim.fn.col(".") == 11)
  keys("0yfx")
  check("operator character find remains inclusive", vim.fn.getreg('"') == "abc x")
  check("no parser keeps normal indentation", vim.bo.indentexpr:find("nvim%-treesitter") == nil)
  check("no parser has no syntax-node maps", vim.fn.maparg("<C-Space>", "n") == "")
  if not has_parsers then
    vim.cmd("enew!")
    vim.bo.filetype = "python"
    check("absent Python parser is tolerated", not vim.treesitter.highlighter.active[vim.api.nvim_get_current_buf()])
    check("no-parser editor stays usable", vim.v.errmsg == "")
    return
  end

  local samples = {
    lua = { "local value = 1" }, vim = { "let g:value = 1" }, vimdoc = { "*fixture* Fixture", "", "A help paragraph.", "" },
    query = { "(identifier) @variable" }, sh = { "#!/bin/sh", "echo hello" }, zsh = { "echo hello" },
    python = { "def hello(value):", "    return value" }, go = { "package main", "func main() {}" },
    gomod = { "module example.invalid/fixture", "", "go 1.23" }, gowork = { "go 1.23", "", "use ." },
    hcl = { 'key = "value"' }, terraform = { 'resource "null_resource" "fixture" {}' },
    ["terraform-vars"] = { 'name = "fixture"' }, yaml = { "name: fixture" }, ["yaml.ansible"] = { "- hosts: all" },
    helm = { "name: {{ .Release.Name }}" }, gotmpl = { "{{ .Name }}" }, dockerfile = { "FROM alpine:3" },
    json = { '{"name": "fixture"}' }, markdown = { "# Fixture", "", "A paragraph." },
    markdown_inline = { "A **bold** word." }, javascript = { "const value = 1;" },
  }
  for ft, lines in pairs(samples) do
    sample(ft, lines)
    local parser = vim.treesitter.get_parser()
    check("parse fixture " .. ft, not parser:parse()[1]:root():has_error())
    check("highlighting starts " .. ft, vim.treesitter.highlighter.active[vim.api.nvim_get_current_buf()] ~= nil)
    check("indentation unchanged " .. ft, not vim.bo.indentexpr:find("nvim%-treesitter"))
    for _, group in ipairs({ "highlights", "injections", "textobjects", "locals", "folds" }) do
      check("query compiles " .. ft .. "/" .. group, pcall(vim.treesitter.query.get, parser:lang(), group))
    end
  end
  local source = {
    "local function first(alpha, beta)", "  local result = helper(alpha, beta)", "  if alpha then",
    "    for index = 1, 2 do", "      print(index)", "    end", "  end", "  return result", "end", "",
    "local function second()", "  return 2", "end", "", "local function third()", "  return 3", "end",
  }
  sample("lua", source)
  for _, key in ipairs({ "a=", "i=", "l=", "r=", "a:", "i:", "l:", "r:", "aa", "ia", "ai", "ii", "al", "il", "af", "if", "am", "im", "ac", "ic" }) do
    check("selection key " .. key, vim.fn.maparg(key, "x") ~= "" and vim.fn.maparg(key, "o") ~= "")
  end
  for _, key in ipairs({ " na", " pa", " n:", " p:", " nm", " pm", "]s", "]z" }) do check("existing key " .. key, vim.fn.maparg(key, "n") ~= "") end
  local function cursor(row, needle)
    local line = vim.api.nvim_buf_get_lines(0, row - 1, row, false)[1]
    vim.api.nvim_win_set_cursor(0, { row, assert(line:find(needle, 1, true)) - 1 })
  end
  cursor(2, "alpha")
  keys("yia")
  check("argument textobject yanks exact argument", vim.fn.getreg('"') == "alpha")
  cursor(2, "alpha")
  keys(" na")
  check("next argument swap", vim.api.nvim_get_current_line() == "  local result = helper(beta, alpha)")
  cursor(2, "alpha")
  keys(" pa")
  check("previous argument swap", vim.api.nvim_get_current_line() == source[2])
  cursor(2, "result")
  keys("yl=")
  check("assignment lhs selection", vim.fn.getreg('"') == "result")
  cursor(2, "result")
  keys("yr=")
  check("assignment rhs selection", vim.fn.getreg('"') == "helper(alpha, beta)")
  cursor(2, "alpha")
  keys("<C-Space>")
  check("native node selection enters visual", vim.fn.mode() == "v")
  local selected = vim.fn.getregion(vim.fn.getpos("v"), vim.fn.getpos("."), { type = "v" })
  keys("<C-Space>")
  local grown = vim.fn.getregion(vim.fn.getpos("v"), vim.fn.getpos("."), { type = "v" })
  check("native node selection expands", #table.concat(grown) > #table.concat(selected))
  keys("<BS>")
  check("Backspace shrinks selection", vim.deep_equal(vim.fn.getregion(vim.fn.getpos("v"), vim.fn.getpos("."), { type = "v" }), selected))
  keys("<Esc>")
  vim.api.nvim_win_set_cursor(0, { 9, 0 })
  keys("]m")
  check("next definition start", vim.fn.line(".") == 11)
  keys(";")
  check("syntax movement repeats", vim.fn.line(".") == 15)
  keys(",")
  check("syntax repeat reverses", vim.fn.line(".") == 11)
  keys("[m")
  check("previous definition start", vim.fn.line(".") == 1)
  keys("]M")
  check("definition end movement", vim.fn.line(".") == 9)
  keys("]s")
  report.scope_position = vim.api.nvim_win_get_cursor(0)
  check("scope movement uses local.scope query", vim.fn.line(".") == 11)
  keys("]z")
  report.fold_position = vim.api.nvim_win_get_cursor(0)
  check("fold query movement works", vim.fn.line(".") == 11 and vim.fn.col(".") == 22)

  sample("lua", { "local first = 1", "local second = 2", "local third = 3" })
  vim.cmd("diffthis")
  vim.cmd("vnew")
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { "local first = 1", "local second = 200", "local third = 3" })
  vim.bo.filetype = "lua"
  vim.cmd("diffthis")
  vim.cmd("diffupdate")
  vim.api.nvim_win_set_cursor(0, { 1, 0 })
  keys("]c")
  check("class key preserves native diff navigation", vim.fn.line(".") == 2)
  vim.cmd("diffoff!")
  vim.cmd("only!")

  sample("javascript", { "const obj = { first: 1, second: 2 };" })
  cursor(1, "first")
  keys("yl:")
  check("custom property lhs", vim.fn.getreg('"') == "first")
  cursor(1, "first")
  keys("yr:")
  check("custom property rhs", vim.fn.getreg('"') == "1")
  cursor(1, "first")
  keys("ya:")
  check("custom property outer", vim.fn.getreg('"') == "first: 1")
  cursor(1, "first")
  keys(" n:")
  check("property swap", vim.api.nvim_get_current_line() == "const obj = { second: 2, first: 1 };")
  vim.bo.filetype = "text"
  check("filetype change removes old syntax maps", vim.fn.maparg("<C-Space>", "n") == "")
  check("filetype change stops old syntax highlighting", not vim.treesitter.highlighter.active[vim.api.nvim_get_current_buf()])
  keys(";")
  check("repeat tolerates buffer without parser", vim.v.errmsg == "")
  local binary = vim.fs.joinpath(vim.fn.stdpath("data"), "site", "parser", "python.so")
  local backup = binary .. ".test-backup"
  assert(vim.uv.fs_rename(binary, backup))
  assert(vim.uv.fs_symlink(vim.fs.joinpath(vim.fs.dirname(vim.fn.stdpath("config")), "never-write-parser.so"), binary))
  local safe, path_error = pcall(syntax.install, { "python" }, true)
  vim.uv.fs_unlink(binary)
  assert(vim.uv.fs_rename(backup, binary))
  check("escaping parser symlink rejected before installation", not safe and tostring(path_error):find("Profile path leaves this checkout", 1, true))
end

local thread = coroutine.create(exercise)
local function step()
  local ok, delay = coroutine.resume(thread)
  if ok and coroutine.status(thread) ~= "dead" then vim.defer_fn(step, delay or 10); return end
  report.ok, report.error = ok, not ok and debug.traceback(thread, tostring(delay)) or nil
  report.messages = vim.fn.execute("messages")
  vim.fn.writefile({ vim.json.encode(report) }, assert(vim.env.SYNTAX_REPORT))
  vim.cmd("qa!")
end
vim.schedule(step)
