return {
  server = "marksman",
  command = "marksman",
  args = { "server" },
  filetypes = { "markdown", "markdown.mdx" },
  roots = { ".marksman.toml", ".git" },
  packages = { "marksman", "markdownlint-cli2", "prettier" },
}
