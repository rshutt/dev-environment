return {
  server = "dockerls", command = "docker-langserver", args = { "--stdio" },
  filetypes = { "dockerfile" }, roots = { "Dockerfile", "Containerfile", ".git" },
  packages = { "dockerfile-language-server" },
}
