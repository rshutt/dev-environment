-- Deterministic policy checks; no external tools, registries or servers needed.
local report = { checks = {} }
local function check(name, value) assert(value, name); report.checks[#report.checks + 1] = name end
local function keys(input)
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(input, true, false, true), "t", false)
  coroutine.yield(30)
end
local function exercise()
  vim.opt.clipboard = ""
  local tools, files, formatting = require("config.tools"), require("config.language_files"), require("config.formatting")
  local root = vim.fs.joinpath(vim.fn.stdpath("config"), ".profile", "language-policy", assert(vim.env.LANGUAGE_POLICY_NAME))
  vim.fn.mkdir(root, "p")
  vim.api.nvim_set_current_dir(root)
  local trace = root .. "/trace.txt"
  vim.env.LANGUAGE_TOOL_TRACE = trace
  vim.fn.writefile({}, trace)
  local function file(path, contents)
    vim.fn.mkdir(vim.fs.dirname(path), "p")
    vim.fn.writefile(contents, path)
  end
  local function executable(path, label, failure)
    file(path, { "#!/bin/sh", 'printf "%s\\n" "' .. label .. ' $*" >> "$LANGUAGE_TOOL_TRACE"', failure and "exit 7" or "sed 's/   / /g'" })
    vim.fn.setfperm(path, "rwx------")
  end
  local function edit(path, contents)
    file(path, contents)
    vim.api.nvim_cmd({ cmd = "edit", args = { path }, bang = true, magic = { file = false } }, {})
  end
  check("no automatic tools installed", not vim.uv.fs_stat(tools.mason_root() .. "/packages/terraform-ls"))
  check("no registry downloaded on startup", not vim.uv.fs_stat(tools.mason_root() .. "/registries/github/mason-org/mason-registry/registry.json"))
  check("Mason setup keeps PATH unchanged", require("mason.settings").current.PATH == "skip")
  check("server activation is explicit", not vim.lsp.is_enabled("tflint"))
  check("Helm only owns template buffers", vim.deep_equal(vim.lsp.config.helm_ls.filetypes, { "helm" }))
  check("Ansible separated from YAML", not vim.list_contains(vim.lsp.config.yamlls.filetypes, "yaml.ansible"))
  check("ShellCheck not duplicated by server", vim.lsp.config.bashls.settings.bashIde.shellcheckPath == "")
  check("Ansible lint not duplicated by server", not vim.lsp.config.ansiblels.settings.ansible.validation.lint.enabled)
  check("Docker and JSON packages reuse the existing formatter", vim.deep_equal(
    tools.packages({ "docker", "json", "yaml" }),
    { "dockerfile-language-server", "json-lsp", "prettier", "yaml-language-server" }
  ))
  check("unknown install group rejected", not pcall(tools.packages, { "invalid" }))
  for _, key in ipairs({ " mp", " l" }) do check("global workflow key " .. key, vim.fn.maparg(key, "n") ~= "") end

  local path = root .. "/settings with spaces.yaml"
  edit(path, { "value:   unchanged" })
  vim.cmd("write")
  check("missing formatter allows saving", vim.fn.readfile(path)[1] == "value:   unchanged")
  formatting.format()
  check("missing manual formatter explains setup", vim.fn.execute("messages"):find("No configured formatter", 1, true) ~= nil)
  local mason_prettier = tools.mason_root() .. "/bin/prettier"
  executable(mason_prettier, "MASON")
  check("Mason is available as fallback", select(2, tools.resolve("prettier", root)) == "Mason")
  local path_bin = root .. "/system-bin"
  executable(path_bin .. "/prettier", "PATH")
  local original_path = vim.env.PATH
  vim.env.PATH = path_bin .. ":" .. original_path
  check("PATH takes precedence over Mason", select(2, tools.resolve("prettier", root)) == "PATH")
  local project_prettier = root .. "/node_modules/.bin/prettier"
  executable(project_prettier, "PROJECT")
  check("project takes precedence over PATH", select(2, tools.resolve("prettier", root)) == "project")
  vim.cmd("write")
  check("project formatter actually runs on save", vim.fn.readfile(path)[1] == "value: unchanged" and vim.fn.readfile(trace)[1]:find("PROJECT", 1, true))
  local before = #vim.fn.readfile(trace)
  vim.cmd("FormatDisable!")
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { "value:   untouched" })
  vim.cmd("write"); formatting.format()
  check("global opt-out protects both entry points", #vim.fn.readfile(trace) == before and vim.fn.readfile(path)[1] == "value:   untouched")
  vim.cmd("FormatEnable!")

  local chart = root .. "/chart"
  file(chart .. "/Chart.yaml", { "apiVersion: v2", "name: test", "version: 0.1.0" })
  local template = chart .. "/templates/nested/config.yaml"
  edit(template, { "name: {{ .Values.name }}" })
  check("nested chart template filetype", vim.bo.filetype == "helm")
  -- Even an explicit user filetype override must not send chart templates to Prettier.
  vim.bo.filetype = "yaml"
  vim.cmd("write"); formatting.format()
  check("chart path remains protected after filetype override", #vim.fn.readfile(trace) == before)
  edit(root .. "/outside.yaml", { "value: {{ .Values.name }}" })
  vim.cmd("write"); formatting.format()
  check("unassociated Go template protected", #vim.fn.readfile(trace) == before)
  edit(root .. "/roles/demo/tasks/main.yml", { "- name: Message", "  ansible.builtin.debug:", '    msg: "{{ value }}"' })
  check("Ansible roles detected", vim.bo.filetype == "yaml.ansible")
  vim.cmd("write"); formatting.format()
  check("quoted Ansible Jinja protected", #vim.fn.readfile(trace) == before)
  edit(root .. "/playbooks/site.yml", { "- hosts: localhost", "  tasks: []" })
  check("Ansible playbook path detected", vim.bo.filetype == "yaml.ansible")
  edit(root .. "/site.yml", { "- name: Local play", "  hosts: localhost", "  tasks: []" })
  check("Ansible playbook content detected", vim.bo.filetype == "yaml.ansible")
  edit(root .. "/values.yaml.j2", { "value: {{ test }}" })
  check("Jinja file excluded from YAML server", vim.bo.filetype == "jinja")

  local tfdir = root .. "/infrastructure"
  local terraform = tfdir .. "/.tools/bin/terraform"
  local tofu = tfdir .. "/.tools/bin/tofu"
  executable(terraform, "TERRAFORM")
  executable(tofu, "TOFU")
  local tf = tfdir .. "/main.tf"
  edit(tf, { "value   = 1" }); vim.cmd("write")
  check("unmarked project chooses Terraform", vim.fn.readfile(trace)[#vim.fn.readfile(trace)] == "TERRAFORM fmt -")
  file(tfdir .. "/.opentofu-version", { "1" })
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { "value   = 2" }); vim.cmd("write")
  check("OpenTofu marker selects tofu", vim.fn.readfile(trace)[#vim.fn.readfile(trace)] == "TOFU fmt -")
  vim.fn.delete(tofu)
  before = #vim.fn.readfile(trace)
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { "value   = 3" }); vim.cmd("write")
  check("missing preferred tofu does not silently use Terraform", #vim.fn.readfile(trace) == before and vim.fn.readfile(tf)[1] == "value   = 3")
  vim.fn.delete(tfdir .. "/.opentofu-version")
  executable(terraform, "FAIL", true)
  vim.cmd("write")
  check("failed formatter still permits saving", vim.fn.readfile(tf)[1] == "value   = 3")

  local task = root .. "/roles/demo/tasks/task with spaces.yml"
  edit(task, { "- ansible.builtin.debug:", "    msg: hello" })
  local ansible = require("lint").linters.ansible_lint()
  local diagnostics = ansible.parser("task with spaces.yml:2:3: name[missing]: Message\n", vim.api.nvim_get_current_buf(), vim.fs.dirname(task))
  check("Ansible relative diagnostics match actual buffer", #diagnostics == 1 and diagnostics[1].source == "ansible-lint" and diagnostics[1].lnum == 1 and diagnostics[1].col == 2)
  check("Ansible lint is offline", vim.list_contains(ansible.args, "--offline"))
  edit(tf, { "variable test {}" })
  local tflint = require("lint").linters.tflint()
  local diagnostic = tflint.parser(vim.json.encode({ issues = { {
    range = { filename = "main.tf", start = { line = 1, column = 1 }, ["end"] = { line = 1, column = 8 } },
    rule = { severity = "warning", name = "test" }, message = "fixture",
  } } }), vim.api.nvim_get_current_buf(), tfdir)
  check("TFLint parses current file with correct coordinates", #diagnostic == 1 and diagnostic[1].lnum == 0 and diagnostic[1].col == 0)
  check("TFLint is module-local and filename-filtered", not vim.list_contains(tflint.args, "--recursive") and vim.list_contains(tflint.args, "--filter=main.tf"))
  local shellcheck = require("lint").linters.shellcheck()
  check("ShellCheck uses buffer text rather than escaped disk paths", shellcheck.stdin and shellcheck.args[2] == "-")
  local python_root = root .. "/python project"
  file(python_root .. "/pyproject.toml", {})
  local function formatter(path, label, expression)
    file(path, { "#!/bin/sh", 'printf "%s\\n" "' .. label .. '" >> "$LANGUAGE_TOOL_TRACE"', "sed '" .. expression .. "'" })
    vim.fn.setfperm(path, "rwx------")
  end
  formatter(python_root .. "/.venv/bin/isort", "ISORT", "s/PYTHON_INPUT/ISORT_OUTPUT/")
  formatter(python_root .. "/.venv/bin/black", "BLACK", "s/ISORT_OUTPUT/BLACK_OUTPUT/")
  vim.fn.writefile({}, trace)
  local python_file = python_root .. "/main with spaces.py"
  edit(python_file, { "# PYTHON_INPUT" }); vim.cmd("write")
  check("Python runs isort then Black", vim.deep_equal(vim.fn.readfile(trace), { "ISORT", "BLACK" }) and vim.fn.readfile(python_file)[1] == "# BLACK_OUTPUT")
  file(python_root .. "/.venv/bin/python", { "#!/bin/sh", "exit 0" })
  vim.fn.setfperm(python_root .. "/.venv/bin/python", "rwx------")
  check("project interpreter is selected before system Python", tools.python(python_root) == python_root .. "/.venv/bin/python")
  file(python_root .. "/.venv/bin/black", { "#!" .. python_root .. "/removed-python", "exit 0" })
  vim.fn.setfperm(python_root .. "/.venv/bin/black", "rwx------")
  local mason_black = tools.mason_root() .. "/bin/black"
  formatter(mason_black, "MASON_BLACK", "s/ISORT_OUTPUT/BLACK_OUTPUT/")
  local selected, source = tools.resolve("black", python_root)
  check("broken project shebang falls back to working tool", selected == mason_black and source == "Mason")
  vim.fn.delete(mason_black)
  check("Ruff formatting does not replace Python chain", vim.lsp.config.ruff.init_options.settings.organizeImports == false)
  check("Pyright preserves type checks without duplicate undefined-name lint", vim.lsp.config.pyright.settings.python.analysis.typeCheckingMode == "basic" and vim.lsp.config.pyright.settings.python.analysis.diagnosticSeverityOverrides.reportUndefinedVariable == "none")
  local go_root = root .. "/go workspace"
  local go_module = go_root .. "/module"
  file(go_root .. "/go.work", { "go 1.23", "use ./module" })
  file(go_module .. "/go.mod", { "module fixture", "go 1.23" })
  local go_file = go_module .. "/main.go"
  formatter(go_module .. "/.tools/bin/goimports", "GOIMPORTS", "s/GO_INPUT/GO_OUTPUT/")
  edit(go_file, { "// GO_INPUT" }); vim.cmd("write")
  check("Go uses goimports on save", vim.fn.readfile(go_file)[1] == "// GO_OUTPUT")
  check("workspace root takes priority over nested module", require("languages.go").root(go_file) == go_root)
  check("Go does not attach to Helm templates", not vim.list_contains(vim.lsp.config.gopls.filetypes, "gotmpl") and not vim.list_contains(vim.lsp.config.gopls.filetypes, "helm"))
  check("runtime Go SDK download disabled", tools.environment(go_module).GOTOOLCHAIN == "local")
  local eclipse_jdtls = vim.fn.stdpath("data") .. "/jdtls-1.64.0/bin/jdtls"
  local mason_jdtls = tools.mason_root() .. "/bin/jdtls"
  formatter(eclipse_jdtls, "ECLIPSE_JDTLS", "s/unused/unused/")
  local java_path, java_source = tools.resolve("jdtls", root)
  check("Java resolves the isolated Eclipse launcher", java_path == eclipse_jdtls and java_source == "Eclipse milestone")
  formatter(mason_jdtls, "MASON_JDTLS", "s/unused/unused/")
  check("Existing Mason JDTLS takes precedence over Eclipse", tools.resolve("jdtls", root) == mason_jdtls)
  vim.fn.delete(mason_jdtls)
  vim.fn.delete(eclipse_jdtls)
  if vim.uv.os_uname().sysname == "Darwin" and vim.uv.os_uname().machine == "arm64" then
    local incompatible = go_module .. "/.tools/bin/goimports"
    local fd = assert(vim.uv.fs_open(incompatible, "w", 448))
    vim.uv.fs_write(fd, string.char(207, 250, 237, 254, 7, 0, 0, 1) .. string.rep("\0", 24), 0)
    vim.uv.fs_close(fd)
    local native = tools.mason_root() .. "/bin/goimports"
    formatter(native, "NATIVE", "s/GO_INPUT/GO_OUTPUT/")
    check("Intel-only tools do not shadow native fallback on arm64", tools.resolve("goimports", go_module) == native)
    vim.fn.delete(native)
  end
  vim.env.PATH = original_path
  vim.fn.delete(mason_prettier)
  check("policy tests start no language servers", #vim.lsp.get_clients() == 0)
end
local thread = coroutine.create(exercise)
local function step()
  local ok, delay = coroutine.resume(thread)
  if ok and coroutine.status(thread) ~= "dead" then vim.defer_fn(step, delay or 10); return end
  report.ok, report.error = ok, not ok and debug.traceback(thread, tostring(delay)) or nil
  report.messages = vim.fn.execute("messages")
  vim.fn.writefile({ vim.json.encode(report) }, assert(vim.env.LANGUAGE_POLICY_REPORT))
  vim.cmd("qa!")
end
vim.schedule(step)
