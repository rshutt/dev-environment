return {
  server = "terraformls", command = "terraform-ls", args = { "serve" },
  filetypes = { "terraform", "terraform-vars" },
  roots = { ".terraform", ".terraform-version", ".opentofu-version", ".tofu-version", ".git" },
  packages = { "terraform-ls", "tflint" },
  init_options = { experimentalFeatures = { validateOnSave = false } },
}
