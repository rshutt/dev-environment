# Architecture proposal for discussion

The baseline choices are now agreed: lazy.nvim with simple startup loading, Neovim 0.13 initially, retain Telescope/nvim-cmp, optional explicit Mason provisioning, and formatting on save. The foundation, navigation/Git and [completion/snippets](completion.md) are implemented. [Supported syntax and textobjects](syntax.md) are also implemented; the first [language/formatting stage](languages.md) covers Terraform, YAML/Helm, Bash and Ansible. [Python and Go](python-go.md) are also implemented. Docker, JSON and other language modules remain upcoming.

## Recommended first decisions

1. **Use lazy.nvim with simple startup loading (agreed; foundation implemented).** Explicit lazy=false specs retain startup loading and Lazy’s upgrade/build/restore UI. Add deferred loading only for a measured need. Commit lazy-lock.json. See [comparison](plugin-manager-comparison.md) and [configuration examples](configuration-design.md).
2. **Use native LSP APIs with nvim-lspconfig definitions (first language stage implemented).** Server definitions still provide maintained platform/command/root knowledge. Keep server activation distinct from installation, and define diagnostics and formatting ownership per language.
3. **Keep Telescope and nvim-cmp initially (agreed; implemented).** Preserve established search and completion behavior while fixing confirmed defects. Contain Plenary temporarily; evaluate supported Telescope branches and stable Blink/native completion as independent changes with identical workflow fixtures. No wholesale Snacks conversion.
4. **Migrate Tree-sitter and textobjects together (implemented).** Supported main APIs now provide native highlighting/selection and explicit parser setup, with existing textobject keys. Ordinary indentation is retained. See [syntax validation](syntax.md).
5. **Preserve formatting on save (first configured languages implemented), with explicit tool provisioning.** No automatic bulk Mason installs on ordinary startup. Use one formatting coordinator and shared save/manual eligibility rules. Respect project formatter configuration and explicit exclusions; protect Helm templates and allow saves when optional formatters are missing. Support system/project executables and optional isolated Mason packages. Do not copy live Python environments.
6. **Preserve behavior before cosmetic reduction.** Keep existing bindings unless we discuss a change. Native comments, tabline, split maximization and terminal-based LazyGit are bounded trials, not automatic removals. Doing, glyph picking, Java and tmux workflows stay usage-unknown until confirmed.

## Neutral module layout

The new Lua module namespace will contain no personal name. Existing live source paths are retained only in audit evidence and inspection scripts.

```text
init.lua
lua/core/{options,keymaps,autocmds,diagnostics}.lua
lua/config/
lua/plugins/{editor,navigation,completion,git,ui}/
lua/languages/
after/lsp/
after/ftplugin/
ftplugin/
scripts/
tests/
docs/
```

Create modules only when they have a clear responsibility; the folders above are a direction, not a requirement to create empty files. Keep private machine overrides out of Git. A language module should state filetypes, roots, executable choices, capabilities, diagnostics and formatting policy. It should not provision the machine simply because a file opens.

## Incremental implementation after discussion

| Stage | Behavior to deliver | Validation |
|---|---|---|
| Minimal editor | Options, neutral modules, native yank highlight, core keymaps and selected manager | Fresh startup, offline second startup, yank, windows/tabs, path isolation |
| Navigation and Git | Familiar explorer/picker and Git actions | File/text search, optional fzf failure, hunks/diff/merge, key scope and prefix delays |
| Completion and supported syntax | Existing completion behavior, explicit capabilities, supported Tree-sitter/textobjects | CR/BS, menu keys, snippets, parser absence, intended textobject keys |
| Prioritized languages | Terraform/OpenTofu, Kubernetes YAML/Helm, Bash, Python, Go, Ansible, Docker, JSON | Disposable files with completion, navigation, diagnostics, save/manual formatting and saved diff checks |
| Portability and recovery | Optional provisioning, tested versions, setup/update/recovery docs | macOS interactive checks; mark Linux/WSL2 untested until actually exercised |

The current Neovim installation, tools, sessions, caches and configuration remain the daily profile. Development runs use NVIM_APPNAME=nvim-dev, with test writes rooted inside this repository. Promotion remains a separate decision after backup and isolated restoration testing.

## Workflow questions to resolve alongside implementation

Which optional workflows should be exercised first: Doing's task store, Java, glyph picking, automatic sessions, tmux pane navigation, and the graphical tabline? None is assumed unused. These answers can refine the staged profile after the manager/module direction is agreed.
