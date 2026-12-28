return {
  server = "jsonls", command = "vscode-json-language-server", args = { "--stdio" },
  filetypes = { "json", "jsonc" }, roots = { "package.json", ".git" },
  packages = { "json-lsp", "prettier" },
  init_options = { provideFormatter = false },
}
