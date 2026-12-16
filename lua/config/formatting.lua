local M = {}

function M.eligible(buf)
  if vim.g.format_disabled or vim.b[buf].format_disabled then return false, "Formatting is disabled" end
  if vim.bo[buf].buftype ~= "" or not vim.bo[buf].modifiable then return false, "Buffer cannot be formatted" end
  local path = vim.api.nvim_buf_get_name(buf)
  if path == "" then return false, "Save the file first" end
  if require("config.language_files").templated(buf) then return false, "Template formatting is protected" end
  if vim.fs.find(".nvim-noformat", { path = vim.fs.dirname(path), upward = true })[1] then
    return false, "Project formatting is disabled by .nvim-noformat"
  end
  return true
end

function M.format()
  local buf = vim.api.nvim_get_current_buf()
  local allowed, reason = M.eligible(buf)
  if not allowed then vim.notify(reason); return end
  local conform = require("conform")
  if #conform.list_formatters_to_run(buf) == 0 then
    vim.notify("No configured formatter is available. See :LanguageTools or :ConformInfo.", vim.log.levels.WARN)
    return
  end
  conform.format({ bufnr = buf, async = false, timeout_ms = 1500, lsp_format = "never" })
end

function M.setup()
  local tools = require("config.tools")
  local function command(name)
    return function(_, ctx) return tools.resolve(name, ctx.dirname) or ("__missing_" .. name) end
  end
  local function condition(_, ctx) return M.eligible(ctx.buf) end
  local function environment(_, ctx) return tools.environment(ctx.dirname) end
  require("conform").setup({
    formatters_by_ft = {
      terraform = { "infrastructure_fmt" }, ["terraform-vars"] = { "infrastructure_fmt" },
      sh = { "shfmt" }, bash = { "shfmt" },
      yaml = { "prettier" }, ["yaml.ansible"] = { "prettier" },
    },
    formatters = {
      infrastructure_fmt = {
        command = function(_, ctx) return tools.terraform(ctx.dirname) or "__missing_terraform_or_tofu" end,
        args = { "fmt", "-" }, stdin = true, condition = condition, env = environment,
      },
      shfmt = { command = command("shfmt"), condition = condition, env = environment },
      prettier = { command = command("prettier"), condition = condition, env = environment },
    },
    format_on_save = function(buf)
      if M.eligible(buf) then return { timeout_ms = 1500, lsp_format = "never" } end
    end,
    notify_no_formatters = false,
  })
  vim.keymap.set({ "n", "x" }, "<leader>mp", M.format, { desc = "Format file or selected range" })
  vim.api.nvim_create_user_command("FormatDisable", function(args)
    if args.bang then vim.g.format_disabled = true else vim.b.format_disabled = true end
  end, { bang = true, desc = "Disable save/manual formatting for buffer (! global)" })
  vim.api.nvim_create_user_command("FormatEnable", function(args)
    if args.bang then vim.g.format_disabled = false else vim.b.format_disabled = false end
  end, { bang = true, desc = "Enable save/manual formatting for buffer (! global)" })
end

return M
