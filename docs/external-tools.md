# External tools and language-service audit

14 December 2026. Read-only filesystem inspection; no live tool was repaired, reinstalled or started. Shell PATH availability is distinct from the live Neovim PATH, which Mason can augment at startup. A present executable or receipt is not a successful version/run check. `/usr/bin/env` being present does not validate the interpreter it will find.

## Findings

- No tree-sitter CLI on this shell PATH: the supported Tree-sitter rewrite needs an explicit optional setup step, not silent parser downloads on startup.
- LazyGit and eslint_d are absent from both inspected shell PATH and Mason bin. LazyGit may exist in a different terminal environment; that remains unverified.
- Five inspected launchers have missing interpreter targets: isort, yamllint, djlsp, rpm_lsp_server and the legacy systemd-language-server launcher. Cleanly reinstall selected tools inside the isolated candidate; do not copy existing environments. The current systemd_lsp definition instead invokes systemd-lsp, so old launcher presence does not establish the new command is available.
- Mason's LSP list has 34 entries / 33 distinct server IDs; vimls is duplicated. Some provisioned tools are not configured as active lint sources. Every proposed language module should state diagnostics, formatting, installation and root policy separately.
- Preserve formatting on save as requested, respecting project formatter configuration and explicit exclusions. Keep manual formatting under the same eligibility rules. Define tflint once as a diagnostic producer unless complementary behavior is demonstrated. Define the intended roles of Pyright, Ruff and pylint. Review the multiple SQL, Markdown and JavaScript services before enabling them together.

## Executable inventory

| Command | Shell PATH | Mason launcher | Missing shebang interpreter | Notes |
|---|---|---|---|---|
| `ansible-language-server` | absent | present | not detected | `#!/usr/bin/env node` |
| `ansible-lint` | absent | present | not detected | `#!/Users/miranda/.local/share/nvim/mason/packages/ansible-lint/venv/bin/python` |
| `arduino-language-server` | absent | present | not detected | `binary or no launcher` |
| `bash-language-server` | absent | present | not detected | `#!/usr/bin/env node` |
| `black` | absent | present | not detected | `#!/Users/miranda/.local/share/nvim/mason/packages/black/venv/bin/python` |
| `cc` | present | absent | not detected | `binary or no launcher` |
| `clangd` | present | present | not detected | `binary or no launcher` |
| `curl` | present | absent | not detected | `binary or no launcher` |
| `djlsp` | absent | present | YES | `#!/Users/randall/.local/share/nvim/mason/packages/django-template-lsp/venv/bin/python` |
| `docker-langserver` | absent | present | not detected | `#!/usr/bin/env node` |
| `eslint_d` | absent | absent | not detected | `binary or no launcher` |
| `fd` | present | absent | not detected | `binary or no launcher` |
| `flake8` | absent | present | not detected | `#!/Users/miranda/.local/share/nvim/mason/packages/flake8/venv/bin/python` |
| `git` | present | absent | not detected | `binary or no launcher` |
| `go` | present | absent | not detected | `binary or no launcher` |
| `golangci-lint-langserver` | absent | present | not detected | `binary or no launcher` |
| `gopls` | present | present | not detected | `binary or no launcher` |
| `groovy-language-server` | absent | present | not detected | `#!/usr/bin/env bash` |
| `helm_ls` | absent | present | not detected | `binary or no launcher` |
| `isort` | present | present | YES | `#!/Users/randall/.local/share/nvim/mason/packages/isort/venv/bin/python` |
| `java` | present | absent | not detected | `binary or no launcher` |
| `jinja-lsp` | absent | present | not detected | `binary or no launcher` |
| `jq-lsp` | absent | present | not detected | `binary or no launcher` |
| `lazygit` | absent | absent | not detected | `binary or no launcher` |
| `lua-language-server` | absent | present | not detected | `#!/usr/bin/env bash` |
| `make` | present | absent | not detected | `binary or no launcher` |
| `marksman` | absent | present | not detected | `binary or no launcher` |
| `node` | present | absent | not detected | `binary or no launcher` |
| `npm` | present | absent | not detected | `binary or no launcher` |
| `prettier` | absent | present | not detected | `#!/usr/bin/env node` |
| `prosemd-lsp` | absent | present | not detected | `binary or no launcher` |
| `pylint` | present | present | not detected | `#!/Users/miranda/.local/share/nvim/mason/packages/pylint/venv/bin/python` |
| `pyright-langserver` | absent | present | not detected | `#!/usr/bin/env node` |
| `python3` | present | absent | not detected | `binary or no launcher` |
| `quick-lint-js` | absent | present | not detected | `binary or no launcher` |
| `remark-language-server` | absent | present | not detected | `#!/usr/bin/env node` |
| `rg` | present | absent | not detected | `binary or no launcher` |
| `rpm_lsp_server` | absent | present | YES | `#!/Users/randall/.local/share/nvim/mason/packages/rpm_lsp_server/venv/bin/python` |
| `ruff` | present | present | not detected | `binary or no launcher` |
| `shellcheck` | absent | present | not detected | `binary or no launcher` |
| `shfmt` | absent | present | not detected | `binary or no launcher` |
| `sql-language-server` | absent | present | not detected | `#! /usr/bin/env node` |
| `sqls` | absent | present | not detected | `binary or no launcher` |
| `stylua` | absent | present | not detected | `binary or no launcher` |
| `systemd-language-server` | absent | present | YES | `#!/Users/randall/.local/share/nvim/mason/packages/systemd-language-server/venv/bin/python` |
| `systemd-lsp` | absent | present | not detected | `binary or no launcher` |
| `tar` | present | absent | not detected | `binary or no launcher` |
| `terraform` | present | absent | not detected | `binary or no launcher` |
| `terraform-ls` | absent | present | not detected | `binary or no launcher` |
| `tflint` | absent | present | not detected | `binary or no launcher` |
| `tmux` | present | absent | not detected | `binary or no launcher` |
| `tofu` | absent | absent | not detected | `binary or no launcher` |
| `tree-sitter` | absent | absent | not detected | `binary or no launcher` |
| `typescript-language-server` | absent | present | not detected | `#!/usr/bin/env node` |
| `unzip` | present | absent | not detected | `binary or no launcher` |
| `vim-language-server` | absent | present | not detected | `#!/usr/bin/env node` |
| `vp` | absent | absent | not detected | `binary or no launcher` |
| `vscode-eslint-language-server` | absent | present | not detected | `#!/usr/bin/env node` |
| `vscode-json-language-server` | absent | present | not detected | `#!/usr/bin/env node` |
| `yaml-language-server` | absent | present | not detected | `#!/usr/bin/env node` |
| `yamllint` | absent | present | YES | `#!/Users/randall/.local/share/nvim/mason/packages/yamllint/venv/bin/python` |

## Configured LSP IDs and pinned definitions

These are the existing ensure_installed declarations, not a recommendation to enable every server. Cmd data comes from the pinned nvim-lspconfig definitions; after/lsp overrides also apply. Four computed commands may prefer project-local executables. Stylua has a real `--lsp` definition and overlaps Lua formatting policy; it is not an invalid server ID merely because StyLua is commonly used as a formatter.

| ID | Definition present | Declared executable |
|---|---|---|
| `ansiblels` | True | `ansible-language-server` |
| `arduino_language_server` | True | `arduino-language-server` |
| `bashls` | True | `bash-language-server` |
| `clangd` | True | `clangd` |
| `djlsp` | True | `djlsp` |
| `dockerls` | True | `docker-langserver` |
| `eslint` | True | `vscode-eslint-language-server` |
| `golangci_lint_ls` | True | `golangci-lint-langserver` |
| `gopls` | True | `gopls` |
| `groovyls` | True | `groovy-language-server` |
| `helm_ls` | True | `helm_ls` |
| `jdtls` | True | `computed / absent` |
| `jinja_lsp` | True | `jinja-lsp` |
| `jqls` | True | `jq-lsp` |
| `jsonls` | True | `vscode-json-language-server` |
| `lua_ls` | True | `lua-language-server` |
| `marksman` | True | `marksman` |
| `oxlint` | True | `vp` |
| `prosemd_lsp` | True | `prosemd-lsp` |
| `pyright` | True | `pyright-langserver` |
| `quick_lint_js` | True | `quick-lint-js` |
| `remark_ls` | True | `remark-language-server` |
| `rpmspec` | True | `rpm_lsp_server` |
| `ruff` | True | `ruff` |
| `sqlls` | True | `sql-language-server` |
| `sqls` | True | `sqls` |
| `stylua` | True | `stylua` |
| `systemd_lsp` | True | `systemd-lsp` |
| `terraformls` | True | `terraform-ls` |
| `tflint` | True | `tflint` |
| `ts_ls` | True | `typescript-language-server` |
| `vimls` | True | `vim-language-server` |
| `yamlls` | True | `yaml-language-server` |

## Reproducibility boundary

[Structured inventory](external-tool-inventory.json) records resolved paths, missing interpreter evidence and installed Mason primary-source package IDs. Package IDs are receipt evidence, not independently verified executable versions. Do not publish private project settings through this audit. Candidate setup should install only selected tools, record their actual versions after isolated execution, and support system/project-managed executables without requiring Mason or admin rights. Linux and WSL2 tool installation remain untested.
