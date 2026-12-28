return {
  server = "helm_ls", command = "helm_ls", args = { "serve" },
  filetypes = { "helm" }, roots = { "Chart.yaml" }, require_root = true,
  packages = { "helm-ls", "yaml-language-server" },
}
