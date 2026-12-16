return {
  server = "yamlls", command = "yaml-language-server", args = { "--stdio" },
  filetypes = { "yaml", "yaml.docker-compose", "yaml.gitlab" }, roots = { ".git" },
  packages = { "yaml-language-server", "prettier" },
  settings = {
    redhat = { telemetry = { enabled = false } },
    yaml = {
      format = { enable = false },
      schemaStore = { enable = false, url = "" },
      schemas = { kubernetes = { "*.k8s.yaml", "*.k8s.yml", "k8s/**/*.yaml", "k8s/**/*.yml", "kubernetes/**/*.yaml", "kubernetes/**/*.yml" } },
    },
  },
}
