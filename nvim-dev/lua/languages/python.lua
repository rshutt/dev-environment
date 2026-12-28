return {
  packages = { "pyright", "ruff", "isort", "black" },
  servers = {
    {
      server = "pyright", command = "pyright-langserver", args = { "--stdio" },
      filetypes = { "python" }, roots = { "pyrightconfig.json", "pyproject.toml", "setup.cfg", "setup.py", "requirements.txt", "Pipfile", ".git" },
      settings = {
        pyright = { disableOrganizeImports = true },
        python = { analysis = {
          typeCheckingMode = "basic", diagnosticMode = "openFilesOnly",
          diagnosticSeverityOverrides = {
            reportUndefinedVariable = "none", reportUnusedImport = "none", reportUnusedVariable = "none",
          },
        } },
      },
      before_init = function(_, config, tools)
        local python = tools.python(config.root_dir)
        if python then config.settings.python.pythonPath = python end
      end,
    },
    {
      server = "ruff", command = "ruff", args = { "server" }, filetypes = { "python" },
      roots = { "pyproject.toml", "ruff.toml", ".ruff.toml", ".git" },
      init_options = { settings = { organizeImports = false, showSyntaxErrors = false } },
      on_attach = function(client) client.server_capabilities.hoverProvider = false end,
    },
  },
}
