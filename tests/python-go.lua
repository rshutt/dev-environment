local report = { checks = {}, clients = {} }
local finished = false
local function check(name, value) assert(value, name); report.checks[#report.checks + 1] = name end
local function pause(ms) coroutine.yield(ms or 60) end
local function wait(name, predicate, timeout)
  local deadline = vim.uv.hrtime() + (timeout or 20000) * 1e6
  while not predicate() and vim.uv.hrtime() < deadline do pause() end
  check(name, predicate())
end
local function file(path, lines)
  vim.fn.mkdir(vim.fs.dirname(path), "p"); vim.fn.writefile(lines, path)
end
local function edit(path) vim.api.nvim_cmd({ cmd = "edit", args = { path }, bang = true, magic = { file = false } }, {}) end
local function request(client, method, params)
  local response = client:request_sync(method, params, 6000, 0)
  assert(response and not response.err, vim.inspect(response))
  return response.result
end
local function attach(name)
  wait(name .. " attaches", function()
    for _, client in ipairs(vim.lsp.get_clients({ bufnr = 0, name = name })) do if client.initialized then return true end end
    return false
  end)
  local client = vim.lsp.get_clients({ bufnr = 0, name = name })[1]
  report.clients[name] = { version = client.server_info, root = client.root_dir }
  check(name .. " leaves formatting to Conform", not client.server_capabilities.documentFormattingProvider)
  check(name .. " advertises cmp snippets", client.config.capabilities.textDocument.completion.completionItem.snippetSupport)
  return client
end
local function line_containing(text)
  for index, line in ipairs(vim.api.nvim_buf_get_lines(0, 0, -1, false)) do
    local column = line:find(text, 1, true)
    if column then return index - 1, column - 1 end
  end
  error("Missing fixture text " .. text)
end
local function exercise()
  vim.opt.clipboard = ""
  local root = assert(vim.env.LANGUAGE_FIXTURE)
  vim.api.nvim_set_current_dir(root)
  local tools, formatting = require("config.tools"), require("config.formatting")
  local pyroot = root .. "/python project"
  file(pyroot .. "/pyproject.toml", {
    '[project]', 'name = "nvim_fixture"', 'version = "0.0.0"', '',
    '[tool.isort]', 'profile = "black"', '', '[tool.black]', 'skip-string-normalization = true', '',
    '[tool.ruff.lint]', 'select = ["F"]',
  })
  local venv = pyroot .. "/.venv"
  local result = vim.system({ assert(tools.python(root)), "-m", "venv", "--without-pip", venv }, { text = true }):wait(20000)
  check("disposable project venv created", result.code == 0)
  local python = venv .. "/bin/python3"
  result = vim.system({ python, "-c", "import sysconfig; print(sysconfig.get_path('purelib'))" }, { text = true }):wait(5000)
  local site = vim.trim(result.stdout)
  check("venv packages stay in fixture", site:sub(1, #venv + 1) == venv .. "/")
  file(site .. "/fixture_only/__init__.py", { "marker: int = 42" })
  local path = pyroot .. "/main with spaces.py"
  file(path, { "import sys", "import os", "from fixture_only import marker", "", 'def greet(name: str) -> str:', ' return f"Hello {name}"', "", "count:int='wrong'", 'message=greet("world")', "print(marker, os.name, missing_name)" })
  edit(path)
  local pyright, ruff = attach("pyright"), attach("ruff")
  check("Python interpreter follows project venv", pyright.config.settings.python.pythonPath == python)
  check("Ruff hover disabled", not ruff.server_capabilities.hoverProvider)
  check("Pyright keeps type checking", pyright.config.settings.python.analysis.typeCheckingMode == "basic")
  local organize = request(ruff, "textDocument/codeAction", {
    textDocument = { uri = vim.uri_from_bufnr(0) },
    range = { start = { line = 0, character = 0 }, ["end"] = { line = 2, character = 0 } },
    context = { diagnostics = {}, only = { "source.organizeImports.ruff" } },
  })
  check("Ruff offers no competing import organizer", not organize or organize == vim.NIL or #organize == 0)
  vim.cmd("write")
  local lines = vim.fn.readfile(path)
  check("isort sorts imports before Black", lines[1] == "import os" and lines[2] == "import sys")
  check("Black applies project string policy and spacing", table.concat(lines, "\n"):find("count: int = 'wrong'", 1, true) ~= nil)
  check("formatting does not silently apply lint fixes", table.concat(lines, "\n"):find("import sys", 1, true) ~= nil)
  local once = table.concat(lines, "\n")
  vim.cmd("write")
  check("Python save formatting is idempotent", table.concat(vim.fn.readfile(path), "\n") == once)
  wait("Ruff and Pyright diagnostics arrive", function()
    local lint, types = false, false
    for _, diagnostic in ipairs(vim.diagnostic.get(0)) do
      lint = lint or diagnostic.code == "F401"
      types = types or diagnostic.code == "reportAssignmentType"
    end
    return lint and types
  end)
  local undefined = 0
  for _, diagnostic in ipairs(vim.diagnostic.get(0)) do
    check("venv dependency resolves", diagnostic.code ~= "reportMissingImports")
    if diagnostic.code == "F821" or diagnostic.code == "reportUndefinedVariable" then undefined = undefined + 1 end
  end
  check("undefined name has one diagnostic owner", undefined == 1)
  require("config.linting").run(nil, true)
  pause(200)
  check("Python has no duplicate CLI linter", require("lint").linters_by_ft.python == nil)
  local row, column = line_containing("greet(")
  -- Find the invocation rather than declaration.
  for index, line in ipairs(lines) do if line:find("message = greet", 1, true) then row, column = index - 1, line:find("greet", 1, true) - 1 end end
  local position = { textDocument = { uri = vim.uri_from_bufnr(0) }, position = { line = row, character = column + 1 } }
  local definition = request(pyright, "textDocument/definition", position)
  check("Python definition responds", definition and next(definition) ~= nil)
  local hover = request(pyright, "textDocument/hover", position)
  check("Python hover responds", hover and hover.contents ~= nil)
  local member_row, member_column = line_containing("os.name")
  local completions = request(pyright, "textDocument/completion", {
    textDocument = { uri = vim.uri_from_bufnr(0) }, position = { line = member_row, character = member_column + 3 },
  })
  check("Python completion responds", completions and #(completions.items or completions) > 0)
  local actions = request(ruff, "textDocument/codeAction", {
    textDocument = { uri = vim.uri_from_bufnr(0) }, range = { start = { line = 0, character = 0 }, ["end"] = { line = #lines - 1, character = 0 } },
    context = { diagnostics = {}, only = { "source.fixAll.ruff" } },
  })
  check("Ruff code actions available without save fixes", actions and #actions > 0)
  local disabled = pyroot .. "/disabled.py"
  file(disabled, { "value=  'untouched'" }); edit(disabled); vim.cmd("FormatDisable")
  vim.cmd("write"); formatting.format()
  check("Python format opt-out preserves bytes", vim.fn.readfile(disabled)[1] == "value=  'untouched'")

  local workspace = root .. "/go workspace"
  file(workspace .. "/go.work", { "go 1.23", "", "use ./module" })
  local module = workspace .. "/module"
  file(module .. "/go.mod", { "module example.invalid/fixture", "", "go 1.23" })
  local gofile = module .. "/main.go"
  file(gofile, { "package main", "", 'import "strings"', "", 'func greet(name string) string {', 'return "hello " + name', '}', 'func main(){fmt.Println(greet("world"))}' })
  edit(gofile)
  local gopls = attach("gopls")
  check("go.work takes precedence over nested go.mod", gopls.root_dir == workspace)
  check("Go runtime toolchain download disabled", tools.environment(module).GOTOOLCHAIN == "local")
  vim.cmd("write")
  local output = table.concat(vim.fn.readfile(gofile), "\n")
  check("goimports adds required import", output:find('import "fmt"', 1, true) ~= nil)
  check("goimports removes unused import", output:find('"strings"', 1, true) == nil)
  check("Go formatting uses gofmt layout", output:find('\treturn "hello " + name', 1, true) ~= nil)
  local first_save = output
  vim.cmd("write")
  check("Go save formatting is idempotent", table.concat(vim.fn.readfile(gofile), "\n") == first_save)
  pause(500)
  row, column = line_containing('greet("world")')
  position = { textDocument = { uri = vim.uri_from_bufnr(0) }, position = { line = row, character = column + 1 } }
  definition = request(gopls, "textDocument/definition", position)
  check("Go definition responds", definition and next(definition) ~= nil)
  hover = request(gopls, "textDocument/hover", position)
  check("Go hover responds", hover and hover.contents ~= nil)
  member_row, member_column = line_containing("fmt.Println")
  completions = request(gopls, "textDocument/completion", {
    textDocument = { uri = vim.uri_from_bufnr(0) }, position = { line = member_row, character = member_column + 4 },
  })
  check("Go completion responds", completions and #(completions.items or completions) > 0)
  vim.api.nvim_buf_set_lines(0, -1, -1, false, { 'var broken int = "wrong"' })
  vim.cmd("write")
  wait("Go type diagnostics arrive", function()
    for _, diagnostic in ipairs(vim.diagnostic.get(0)) do if diagnostic.source == "compiler" then return true end end
    return false
  end)
  check("Go has no duplicate external lint server", #vim.lsp.get_clients({ name = "golangci_lint_ls" }) == 0)
end
local timer = assert(vim.uv.new_timer())
local function finish(ok, err)
  if finished then return end
  finished = true; timer:stop(); timer:close()
  report.ok, report.error = ok, err
  report.messages = vim.fn.execute("messages")
  for _, client in ipairs(vim.lsp.get_clients()) do client:stop(true) end
  vim.fn.writefile({ vim.json.encode(report) }, assert(vim.env.LANGUAGE_REPORT))
  vim.cmd("qa!")
end
local thread = coroutine.create(exercise)
local function step()
  if finished then return end
  local ok, delay = coroutine.resume(thread)
  if ok and coroutine.status(thread) ~= "dead" then vim.defer_fn(step, delay or 10)
  else finish(ok, not ok and debug.traceback(thread, tostring(delay)) or nil) end
end
timer:start(120000, 0, vim.schedule_wrap(function() finish(false, "Python/Go integration timed out") end))
vim.schedule(step)
