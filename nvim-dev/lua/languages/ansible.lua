return {
  server = "ansiblels", command = "ansible-language-server", args = { "--stdio" },
  filetypes = { "yaml.ansible" }, roots = { "ansible.cfg", ".ansible-lint", ".ansible-lint.yml", "playbooks", "roles", ".git" },
  packages = { "ansible-language-server", "ansible-lint", "prettier" },
  settings = { ansible = {
    executionEnvironment = { enabled = false },
    validation = { enabled = true, lint = { enabled = false } },
  } },
}
