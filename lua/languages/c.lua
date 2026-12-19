return {
  server = "clangd",
  command = "clangd",
  args = { "--background-index" },
  filetypes = { "c", "cpp" },
  roots = { "compile_commands.json", "compile_flags.txt", ".clangd", ".clang-format", ".git" },
  packages = { "clangd", "clang-format" },
}
