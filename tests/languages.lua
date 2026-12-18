-- Real tools run only against disposable files under the candidate profile.
local report = { checks = {}, clients = {} }
local finished = false
local function check(name, value)
  assert(value, name)
  report.checks[#report.checks + 1] = name
end
local function pause(ms) coroutine.yield(ms or 50) end
local function wait(name, predicate, timeout)
  local deadline = vim.uv.hrtime() + (timeout or 15000) * 1e6
  while not predicate() and vim.uv.hrtime() < deadline do pause(50) end
  check(name, predicate())
end
local function write(path, lines)
  vim.fn.mkdir(vim.fs.dirname(path), "p")
  vim.fn.writefile(lines, path)
end
local function edit(path)
  vim.api.nvim_cmd({ cmd = "edit", args = { path }, bang = true, magic = { file = false } }, {})
end
local function keys(input)
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(input, true, false, true), "t", false)
  pause(60)
end
local function request(client, method, params, buf)
  local response = client:request_sync(method, params, 4000, buf)
  assert(response and not response.err, vim.inspect(response))
  return response.result
end
local function attached(name)
  wait(name .. " attaches", function()
    for _, client in ipairs(vim.lsp.get_clients({ bufnr = 0, name = name })) do if client.initialized then return true end end
    return false
  end)
  local client = vim.lsp.get_clients({ bufnr = 0, name = name })[1]
  report.clients[name] = { name = client.name, version = client.server_info, root = client.root_dir }
  check(name .. " receives snippet capabilities", client.config.capabilities.textDocument.completion.completionItem.snippetSupport)
  check(name .. " does not own formatting", not client.server_capabilities.documentFormattingProvider and not client.server_capabilities.documentRangeFormattingProvider)
  return client
end

local function exercise()
  vim.opt.clipboard = ""
  local root = assert(vim.env.LANGUAGE_FIXTURE)
  vim.api.nvim_set_current_dir(root)
  local tools, formatting = require("config.tools"), require("config.formatting")
  check("Mason retains PATH precedence", require("mason.settings").current.PATH == "skip")
  check("Mason automatic refresh disabled", not require("mason.settings").current.registry_cache.refresh)
  check("infrastructure groups deduplicate to ten packages", #tools.packages({ "terraform", "yaml", "helm", "bash", "ansible" }) == 10)
  local shell = root .. "/shell with spaces/test script.sh"
  write(shell, { "#!/usr/bin/env bash", "function greet() {", "echo hello", "}", "greet", "echo $unquoted" })
  edit(shell)
  check("shell filetype sh", vim.bo.filetype == "sh")
  local bash = attached("bashls")
  check("server ShellCheck disabled", bash.config.settings.bashIde.shellcheckPath == "")
  for _, key in ipairs({ "gR", "gD", "gd", "gi", "gt", "K", " ca", " rn", " rs" }) do check("restored LSP mapping " .. key, vim.fn.maparg(key, "n") ~= "") end
  vim.cmd("write")
  check("shfmt on save", vim.fn.readfile(shell)[3] == "  echo hello")
  wait("ShellCheck diagnostics arrive", function()
    for _, diagnostic in ipairs(vim.diagnostic.get(0)) do if diagnostic.source == "shellcheck" then return true end end
    return false
  end)
  local ns = require("lint").get_namespace("shellcheck")
  check("one ShellCheck namespace has zero-based location", vim.diagnostic.get(0, { namespace = ns })[1].lnum >= 0)
  vim.api.nvim_win_set_cursor(0, { 5, 1 })
  local definition = request(bash, "textDocument/definition", vim.lsp.util.make_position_params(0, bash.offset_encoding), 0)
  check("real Bash definition response", definition and next(definition) ~= nil)
  local old = bash.id
  require("config.lsp").restart()
  wait("restart creates a new client", function()
    local clients = vim.lsp.get_clients({ bufnr = 0, name = "bashls" })
    return #clients == 1 and clients[1].id ~= old and clients[1].initialized
  end)
  local range_file = root .. "/shell with spaces/range.sh"
  write(range_file, { "#!/usr/bin/env bash", "if true; then", "echo first", "fi", "", "if true; then", "echo second", "fi" })
  edit(range_file)
  vim.api.nvim_win_set_cursor(0, { 3, 0 })
  keys("V")
  keys(" mp")
  keys("<Esc>")
  check("visual manual formatting changes selected line", vim.api.nvim_buf_get_lines(0, 2, 3, false)[1] == "  echo first")
  check("visual manual formatting leaves unselected block alone", vim.api.nvim_buf_get_lines(0, 6, 7, false)[1] == "echo second")

  local yaml = root .. "/yaml/settings.yaml"
  write(root .. "/yaml/.prettierrc.json", { '{"tabWidth": 4}' })
  write(yaml, { "name:   fixture", "nested:", "  value:   true" })
  edit(yaml)
  attached("yamlls")
  check("plain YAML is not Ansible", vim.bo.filetype == "yaml" and #vim.lsp.get_clients({ bufnr = 0, name = "ansiblels" }) == 0)
  vim.cmd("write")
  check("YAML formats on save with project configuration", vim.deep_equal(vim.fn.readfile(yaml), { "name: fixture", "nested:", "    value: true" }))
  local broken_yaml = root .. "/yaml/broken.yaml"
  write(broken_yaml, { "value: [" }); edit(broken_yaml)
  wait("YAML syntax diagnostics arrive", function()
    for _, diagnostic in ipairs(vim.diagnostic.get(0)) do if diagnostic.source == "YAML" then return true end end
    return false
  end)
  write(root .. "/yaml/.prettierignore", { "ignored.yaml" })
  local ignored = root .. "/yaml/ignored.yaml"
  write(ignored, { "value:   unchanged" }); edit(ignored); vim.cmd("write")
  check("Prettier ignores respected", vim.fn.readfile(ignored)[1] == "value:   unchanged")
  edit(yaml)
  vim.cmd("FormatDisable")
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { "value:   untouched" })
  vim.cmd("write"); formatting.format()
  check("buffer opt-out applies to save and manual", vim.fn.readfile(yaml)[1] == "value:   untouched" and vim.api.nvim_get_current_line() == "value:   untouched")
  vim.cmd("FormatEnable")
  formatting.format()
  check("manual format restored", vim.api.nvim_get_current_line() == "value: untouched")
  vim.cmd("write")
  write(root .. "/yaml/.nvim-noformat", {})
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { "value:   excluded" })
  vim.cmd("write"); formatting.format()
  check("project opt-out shared by both paths", vim.fn.readfile(yaml)[1] == "value:   excluded" and vim.api.nvim_get_current_line() == "value:   excluded")
  vim.fn.delete(root .. "/yaml/.nvim-noformat")

  local chart = root .. "/standalone-chart"
  write(chart .. "/Chart.yaml", { "apiVersion: v2", "name: fixture", "version: 0.1.0" })
  local template = chart .. "/templates/configmap.yaml"
  local contents = { "apiVersion: v1", "kind: ConfigMap", "metadata:", "  name: {{ .Release.Name }}", "data:", "  value: unchanged" }
  write(template, contents); edit(template)
  check("standalone chart detected outside charts directory", vim.bo.filetype == "helm")
  attached("helm_ls")
  check("Helm is not also attached to generic YAML", #vim.lsp.get_clients({ bufnr = 0, name = "yamlls" }) == 0)
  vim.cmd("write"); formatting.format()
  check("Helm save/manual preserve bytes", vim.deep_equal(vim.fn.readfile(template), contents) and vim.deep_equal(vim.api.nvim_buf_get_lines(0, 0, -1, false), contents))
  local stray = root .. "/yaml/outside-chart.yaml"
  local templated = { "name: {{ .Values.name }}" }
  write(stray, templated); edit(stray); vim.cmd("write"); formatting.format()
  check("template guard independent of chart path", vim.deep_equal(vim.fn.readfile(stray), templated))

  local ansible_root = root .. "/ansible"
  write(ansible_root .. "/ansible.cfg", { "[defaults]", "inventory = inventory.ini" })
  write(ansible_root .. "/inventory.ini", { "localhost ansible_connection=local" })
  write(ansible_root .. "/.ansible-lint", { "profile: basic", "offline: true" })
  local task = ansible_root .. "/roles/demo/tasks/main.yml"
  write(task, { "- ansible.builtin.debug:", "    msg:    hello" })
  edit(task)
  check("role task detected as Ansible", vim.bo.filetype == "yaml.ansible")
  local ansible = attached("ansiblels")
  check("Ansible server lint disabled", not ansible.config.settings.ansible.validation.lint.enabled)
  check("Ansible has a working isolated CLI", tools.resolve("ansible", ansible_root) ~= nil)
  check("Ansible has no generic YAML client", #vim.lsp.get_clients({ bufnr = 0, name = "yamlls" }) == 0)
  local hover = request(ansible, "textDocument/hover", {
    textDocument = { uri = vim.uri_from_bufnr(0) }, position = { line = 0, character = 10 },
  }, 0)
  check("Ansible module documentation responds", hover and hover.contents ~= nil)
  vim.cmd("write")
  check("ordinary Ansible YAML formats", vim.fn.readfile(task)[2] == "    msg: hello")
  require("config.linting").run(nil, true)
  wait("real ansible-lint diagnostic arrives", function()
    for _, d in ipairs(vim.diagnostic.get(0)) do if d.source == "ansible-lint" then return true end end
    return false
  end, 30000)
  local jinja = { "- name: Template", "  ansible.builtin.debug:", '    msg: "{{ example }}"' }
  vim.api.nvim_buf_set_lines(0, 0, -1, false, jinja)
  vim.cmd("write"); formatting.format()
  check("Ansible Jinja protected on both paths", vim.deep_equal(vim.fn.readfile(task), jinja))
  local playbook = ansible_root .. "/site.yml"
  write(playbook, { "- hosts: localhost", "  tasks: []" }); edit(playbook)
  check("content detects flat playbook", vim.bo.filetype == "yaml.ansible")

  local tf = root .. "/terraform/main.tf"
  write(tf, { 'variable "message" {', 'type=string', 'default="hello"', '}', 'output "message" {', 'value=var.message', '}' })
  edit(tf)
  local terraform = attached("terraformls")
  vim.cmd("write")
  check("Terraform formats on save", vim.fn.readfile(tf)[2] == "  type    = string")
  local complete = request(terraform, "textDocument/completion", {
    textDocument = { uri = vim.uri_from_bufnr(0) }, position = { line = 0, character = 0 },
  }, 0)
  check("real Terraform completion response", complete and next(complete) ~= nil)
  -- Trigger a rule with no provider plugins or terraform init required.
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { 'variable "unused" {', '  type = string', '}' })
  vim.cmd("write")
  require("config.linting").run(nil, true)
  wait("TFLint diagnostic arrives", function()
    for _, diagnostic in ipairs(vim.diagnostic.get(0)) do if diagnostic.source == "tflint" then return true end end
    return false
  end)
  local diagnostics = vim.diagnostic.get(0, { namespace = require("lint").get_namespace("tflint") })
  check("TFLint location corrected to zero based", diagnostics[1].lnum == 0)
  check("TFLint has one diagnostic owner", #vim.lsp.get_clients({ name = "tflint" }) == 0)

  local dockerfile = root .. "/containers/Dockerfile"
  local docker_lines = { "FROM scratch", "NOTANINSTRUCTION value" }
  write(dockerfile, docker_lines)
  edit(dockerfile)
  local docker = attached("dockerls")
  wait("Dockerfile reports invalid instruction", function()
    return #vim.diagnostic.get(0) > 0
  end)
  vim.cmd("write")
  check("Dockerfile save preserves contents", vim.deep_equal(vim.fn.readfile(dockerfile), docker_lines))
  local docker_completion = request(docker, "textDocument/completion", {
    textDocument = { uri = vim.uri_from_bufnr(0) }, position = { line = 1, character = 0 },
  }, 0)
  check("Dockerfile provides completion", docker_completion and #(docker_completion.items or docker_completion) > 0)

  local compose = root .. "/containers/compose.override.yml"
  write(compose, { "services:", "  demo:", "    image:   alpine" })
  edit(compose)
  check("Compose uses its YAML filetype", vim.bo.filetype == "yaml.docker-compose")
  attached("yamlls")
  check("Dockerfile server stays out of Compose", #vim.lsp.get_clients({ bufnr = 0, name = "dockerls" }) == 0)
  vim.cmd("write")
  check("Compose formats through YAML workflow", vim.fn.readfile(compose)[3] == "    image: alpine")

  local schema = root .. "/json/schema.json"
  write(schema, { '{"type":"object","properties":{"name":{"type":"string","enum":["fixture"]}}}' })
  local json = root .. "/json/settings.json"
  write(json, { vim.json.encode({ ["$schema"] = vim.uri_from_fname(schema), name = 42 }) })
  edit(json)
  local jsonls = attached("jsonls")
  wait("JSON local schema reports a type mismatch", function()
    for _, diagnostic in ipairs(vim.diagnostic.get(0)) do
      if diagnostic.message:find("Expected", 1, true) and diagnostic.message:find("string", 1, true) then return true end
    end
    return false
  end)
  vim.cmd("write")
  check("JSON formats on save", #vim.fn.readfile(json) > 1)
  local row, column
  for index, line in ipairs(vim.fn.readfile(json)) do
    local value = line:find("42", 1, true)
    if line:find('"name"', 1, true) and value then row, column = index - 1, value - 1 end
  end
  local json_completion = request(jsonls, "textDocument/completion", {
    textDocument = { uri = vim.uri_from_bufnr(0) }, position = { line = row, character = column },
  }, 0)
  check("JSON completes a value from the local schema", json_completion and vim.iter(json_completion.items or json_completion):any(function(item)
    return item.label:find("fixture", 1, true) ~= nil
  end))
  local jsonc = root .. "/json/settings.jsonc"
  write(jsonc, { "{", "  // keep this comment", '  "name":    "fixture"', "}" })
  edit(jsonc)
  check("JSONC filetype detected", vim.bo.filetype == "jsonc")
  attached("jsonls")
  vim.cmd("write")
  local formatted_jsonc = table.concat(vim.fn.readfile(jsonc), "\n")
  check("JSONC formats and preserves comments", formatted_jsonc:find("// keep this comment", 1, true)
    and formatted_jsonc:find('"name": "fixture"', 1, true))
  report.messages = vim.fn.execute("messages")
end

local timer = assert(vim.uv.new_timer())
local function finish(ok, err)
  if finished then return end
  finished = true
  timer:stop(); timer:close()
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
timer:start(90000, 0, vim.schedule_wrap(function() finish(false, "Language integration timed out") end))
vim.schedule(step)
