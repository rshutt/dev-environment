return {
  server = "gopls", command = "gopls", args = {},
  filetypes = { "go", "gomod", "gowork" }, roots = { "go.work", "go.mod" },
  root = function(filename)
    -- A workspace can contain nested module roots; prefer its go.work.
    return vim.fs.root(filename, { "go.work" }) or vim.fs.root(filename, { "go.mod" })
  end,
  packages = { "gopls", "goimports" },
  settings = { gopls = { semanticTokens = true } },
}
