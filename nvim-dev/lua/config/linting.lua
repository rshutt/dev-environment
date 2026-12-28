local M = {}
local names = { sh = "shellcheck", bash = "shellcheck", terraform = "tflint", ["yaml.ansible"] = "ansible_lint", markdown = "markdownlint-cli2" }

function M.run(buf, manual)
  buf = buf or vim.api.nvim_get_current_buf()
  local name = names[vim.bo[buf].filetype]
  local path = vim.api.nvim_buf_get_name(buf)
  if not name and manual and vim.list_contains({ "python", "go", "java", "c", "cpp" }, vim.bo[buf].filetype) then
    local clients, requested = vim.lsp.get_clients({ bufnr = buf }), false
    for _, client in ipairs(clients) do
      if client:supports_method("textDocument/diagnostic", buf) then
        client:request("textDocument/diagnostic", { textDocument = { uri = vim.uri_from_bufnr(buf) } }, nil, buf)
        requested = true
      end
    end
    if not requested then
      vim.notify(#clients > 0 and "Language-server diagnostics refresh on edits and save." or "No language server attached. See :LanguageTools.")
    end
    return
  end
  if not name or path == "" or vim.bo[buf].buftype ~= "" then return end
  -- Ansible's linter understands Jinja in YAML; protecting formatting does
  -- not require suppressing its diagnostics.
  if name ~= "ansible_lint" and require("config.language_files").templated(buf) then return end
  if name ~= "shellcheck" and vim.bo[buf].modified then
    if manual then vim.notify("Save the file before running this linter.") end
    return
  end
  local command = name == "ansible_lint" and "ansible-lint" or name
  if not require("config.tools").resolve(command, vim.fs.dirname(path)) then
    if manual then vim.notify(command .. " is missing. See :LanguageTools.", vim.log.levels.WARN) end
    return
  end
  vim.api.nvim_buf_call(buf, function() require("lint").try_lint({ name }, { cwd = vim.fs.dirname(path) }) end)
end

function M.setup()
  local lint, tools = require("lint"), require("config.tools")
  for filetype, name in pairs(names) do lint.linters_by_ft[filetype] = { name } end
  for name, command in pairs({ shellcheck = "shellcheck", tflint = "tflint", ansible_lint = "ansible-lint", ["markdownlint-cli2"] = "markdownlint-cli2" }) do
    local base = vim.deepcopy(lint.linters[name])
    lint.linters[name] = function()
      local directory = vim.fs.dirname(vim.api.nvim_buf_get_name(0))
      local definition = vim.deepcopy(base)
      definition.cmd = tools.resolve(command, directory) or command
      definition.env = vim.tbl_extend("force", vim.fn.environ(), tools.environment(directory))
      if name == "shellcheck" then
        -- Lint current text via stdin; do not shell-escape a literal filename
        -- (the audited definition mishandled filenames containing spaces).
        definition.args = { "--format=json1", "-" }
      elseif name == "ansible_lint" then
        definition.args = { "--offline", "--format=pep8", "--nocolor" }
        -- pep8 output is relative to the linter cwd. The audited errorformat
        -- adapter resolved it against the editor cwd and dropped diagnostics.
        definition.parser = require("lint.parser").from_pattern(function(line)
          local file, row, col, message = line:match("^(.-):(%d+):(%d+):%s*(.*)$")
          if not file then file, row, message = line:match("^(.-):(%d+):%s*(.*)$"); col = "1" end
          if file then return { file, row, col, message } end
          return {}
        end, { "file", "lnum", "col", "message" }, nil, { source = "ansible-lint", severity = vim.diagnostic.severity.WARN })
      elseif name == "tflint" then
        definition.args = { "--format=json", "--filter=" .. vim.fs.basename(vim.api.nvim_buf_get_name(0)) }
        local config = vim.fs.find(".tflint.hcl", { path = directory, upward = true })[1]
        if config then definition.args[#definition.args + 1] = "--config=" .. config end
        definition.parser = function(output, bufnr, cwd)
          if output == "" then return {} end
          local data, diagnostics = vim.json.decode(output), {}
          for _, issue in ipairs(data.issues or {}) do
            local filename = issue.range.filename
            if filename:sub(1, 1) ~= "/" then filename = vim.fs.joinpath(cwd, filename) end
            if vim.fs.normalize(filename) == vim.fs.normalize(vim.api.nvim_buf_get_name(bufnr)) then
              diagnostics[#diagnostics + 1] = {
                lnum = issue.range.start.line - 1, col = issue.range.start.column - 1,
                end_lnum = issue.range["end"].line - 1, end_col = issue.range["end"].column,
                severity = ({ error = vim.diagnostic.severity.ERROR, warning = vim.diagnostic.severity.WARN, notice = vim.diagnostic.severity.INFO })[issue.rule.severity],
                source = "tflint", code = issue.rule.name, message = issue.message,
              }
            end
          end
          return diagnostics
        end
      end
      return definition
    end
  end
  local group = vim.api.nvim_create_augroup("EditorLint", { clear = true })
  vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost" }, { group = group, callback = function(event) M.run(event.buf) end })
  vim.keymap.set("n", "<leader>l", function() M.run(nil, true) end, { desc = "Lint current file" })
end

return M
