local report = { checks = {} }
local function check(name, value)
  assert(value, name)
  report.checks[#report.checks + 1] = name
end
local function wait(name, predicate)
  local deadline = vim.uv.hrtime() + 4e9
  while not predicate() and vim.uv.hrtime() < deadline do coroutine.yield(20) end
  check(name, predicate())
end
local function keys(input)
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(input, true, false, true), "t", false)
  coroutine.yield(50)
end

local function exercise()
  vim.opt.clipboard = ""
  vim.o.lines, vim.o.columns = 40, 120
  local cmp, ls = require("cmp"), require("luasnip")
  local stats = require("config.completion_stats")
  local config = cmp.get_config()
  check("four existing completion sources", vim.deep_equal(vim.tbl_map(function(source) return source.name end, config.sources), { "nvim_lsp", "luasnip", "buffer", "path" }))
  for _, key in ipairs({ "<C-k>", "<C-j>", "<C-b>", "<C-f>", "<C-Space>", "<C-e>", "<CR>", "<Tab>", "<S-Tab>" }) do
    check("completion mapping " .. key, config.mapping[require("cmp.utils.keymap").normalize(key)] ~= nil)
  end
  check("explicit selection required", config.preselect == cmp.PreselectMode.None)
  check("future LSP snippet capabilities", vim.lsp.config["*"].capabilities.textDocument.completion.completionItem.snippetSupport)
  check("no servers started", #vim.lsp.get_clients() == 0)
  stats.reset()
  stats.setup(cmp); stats.setup(cmp)

  vim.cmd("enew!")
  vim.bo.filetype = "python"
  wait("friendly snippets loaded", function() return #ls.get_snippets("python") > 0 end)
  -- Use one deterministic snippet so completion text and placeholders are
  -- asserted independently of friendly-snippets' evolving library contents.
  ls.add_snippets("python", { ls.parser.parse_snippet("auditcompletion", "call(${1:first}, ${2:second})$0") })
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { "auditcompletion" })
  vim.api.nvim_win_set_cursor(0, { 1, #"auditcompletion" - 1 })
  keys("A")
  cmp.complete({ config = { sources = { { name = "luasnip" } } } })
  wait("snippet appears in completion menu", function() return cmp.visible() and #cmp.get_entries() > 0 end)
  check("menu display alone does not count", stats.read().luasnip == 0)
  keys("<C-j>")
  check("Ctrl-j selects suggestion", cmp.get_selected_entry() ~= nil)
  keys("<CR>")
  wait("Enter expands snippet and records source", function() return stats.read().luasnip == 1 end)
  check("snippet expanded", vim.api.nvim_get_current_line() == "call(first, second)")
  local first = ls.session.current_nodes[vim.api.nvim_get_current_buf()]
  keys("<Tab>")
  check("Tab jumps forward in select mode", ls.session.current_nodes[vim.api.nvim_get_current_buf()].pos == 2)
  keys("<S-Tab>")
  check("Shift-Tab jumps backward", ls.session.current_nodes[vim.api.nvim_get_current_buf()] == first)
  keys("replacement")
  check("typing replaces selected placeholder", vim.api.nvim_get_current_line() == "call(replacement, second)")
  keys("<Tab>")
  check("Tab jumps forward in insert mode", ls.session.current_nodes[vim.api.nvim_get_current_buf()].pos == 2)
  keys("<Tab>")
  check("Tab reaches final stop", not ls.locally_jumpable(1))
  local fallback = false
  require("config.completion").jump(1, function() fallback = true end)
  check("Tab falls back outside active snippet", fallback)

  keys("<Esc>")
  vim.cmd("enew!")
  keys("i<Tab>")
  check("ordinary Tab still indents", vim.api.nvim_get_current_line() == "  ")
  keys("<Esc>")
  vim.cmd("enew!")
  vim.bo.filetype = "text"
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { "uniquebufferword", "uniquebuf" })
  vim.api.nvim_win_set_cursor(0, { 2, #"uniquebuf" - 1 })
  keys("A")
  cmp.complete({ config = { sources = { { name = "buffer" } } } })
  wait("buffer completion appears", function() return cmp.visible() and #cmp.get_entries() > 0 end)
  keys("<C-e>")
  wait("Ctrl-e dismisses menu", function() return not cmp.visible() end)
  check("dismissal does not count", stats.read().buffer == 0)
  cmp.complete({ config = { sources = { { name = "buffer" } } } })
  wait("buffer menu reopened", cmp.visible)
  keys("<C-j><CR>")
  wait("buffer acceptance counted", function() return stats.read().buffer == 1 end)
  check("buffer text accepted", vim.api.nvim_get_current_line() == "uniquebufferword")
  keys("<Esc>")

  local fixture = vim.fs.joinpath(vim.fn.stdpath("state"), "completion-files")
  vim.fn.mkdir(fixture, "p")
  vim.fn.writefile({ "fixture" }, vim.fs.joinpath(fixture, "metricfixture.txt"))
  vim.api.nvim_set_current_dir(fixture)
  vim.cmd("enew!")
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { "./metricfix" })
  keys("A")
  cmp.complete({ config = { sources = { { name = "path" } } } })
  wait("filesystem completion appears", cmp.visible)
  keys("<C-j><CR>")
  wait("path acceptance counted", function() return stats.read().path == 1 end)
  check("filesystem path accepted", vim.api.nvim_get_current_line() == "./metricfixture.txt")
  keys("<Esc>")

  -- Synthetic LSP response source: no external server is installed or launched.
  local id = cmp.register_source("nvim_lsp", {
    complete = function(_, _, callback)
      callback({ { label = "syntheticserver", insertText = "server(${1:argument})$0", insertTextFormat = 2 } })
    end,
  })
  vim.cmd("enew!")
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { "synthetic" })
  keys("A")
  cmp.complete({ config = { sources = { { name = "nvim_lsp" } } } })
  wait("LSP-style snippet completion appears", cmp.visible)
  keys("<C-j><CR>")
  wait("LSP selection attributed to LSP", function() return stats.read().nvim_lsp == 1 end)
  check("LSP-style snippet expands through LuaSnip", vim.api.nvim_get_current_line() == "server(argument)")
  check("LSP expansion does not double count LuaSnip", stats.read().luasnip == 1)
  cmp.unregister_source(id)
  keys("<Esc>")

  local _, file = (function()
    local dir = vim.fs.joinpath(vim.fn.stdpath("state"), "completion-metrics")
    return dir, vim.fs.joinpath(dir, "accepted-sources.log")
  end)()
  check("only source names written", vim.deep_equal(vim.fn.readfile(file), { "luasnip", "buffer", "path", "nvim_lsp" }))
  package.loaded["config.completion_stats"] = nil
  local reloaded = require("config.completion_stats")
  check("counts survive module reload", reloaded.read().buffer == 1 and reloaded.read().nvim_lsp == 1)
  vim.cmd("CompletionStats")
  check("stats report includes totals", vim.fn.execute("messages"):find("Accepted completions: 4", 1, true) ~= nil)
  vim.cmd("CompletionStatsReset")
  check("reset clears persistent counts", #vim.fn.readfile(file) == 0)
  -- A metrics filesystem failure must not break a confirmation callback.
  vim.uv.fs_unlink(file)
  vim.uv.fs_symlink(vim.fs.joinpath(vim.fn.stdpath("config"), "init.lua"), file)
  check("linked metrics file rejected without throwing", stats.record("path") == false)
  vim.uv.fs_unlink(file)
end

local thread = coroutine.create(exercise)
local function step()
  local ok, delay = coroutine.resume(thread)
  if ok and coroutine.status(thread) ~= "dead" then
    vim.defer_fn(step, delay or 10)
    return
  end
  report.ok, report.error = ok, not ok and debug.traceback(thread, tostring(delay)) or nil
  report.messages = vim.fn.execute("messages")
  vim.fn.writefile({ vim.json.encode(report) }, assert(vim.env.COMPLETION_REPORT))
  vim.cmd("qa!")
end
vim.schedule(step)
