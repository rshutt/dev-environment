return {
  server = "bashls", command = "bash-language-server", args = { "start" },
  filetypes = { "sh", "bash" }, roots = { ".git" },
  packages = { "bash-language-server", "shellcheck", "shfmt" },
  settings = { bashIde = { shellcheckPath = "", shfmt = { path = "" }, globPattern = "*@(.sh|.inc|.bash|.command)" } },
}
