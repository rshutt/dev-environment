# Language services and formatting

Implemented 16 December 2026 on `codex/neovim-lsp-and-formatting`, from clean
main after the syntax merge. This first language stage covers Terraform/OpenTofu,
YAML/Kubernetes, Helm, Bash and Ansible. [Python and Go](python-go.md) were added
in the follow-up stage. There are 28 locked plugins.

## Responsibilities

| Language | Native LSP client | Lint owner | Formatting owner |
|---|---|---|---|
| Terraform/variable files | terraform-ls | TFLint CLI for Terraform modules | Terraform/OpenTofu `fmt` through Conform |
| YAML/Kubernetes | yaml-language-server | Server syntax/schema validation | Prettier through Conform |
| Helm templates | helm-ls, with its YAML integration | helm-ls | Protected; no generic YAML rewrite |
| Bash/`sh` | bash-language-server | ShellCheck CLI through nvim-lint | shfmt through Conform |
| Ansible | ansible-language-server | ansible-lint CLI through nvim-lint; server syntax validation | Prettier for ordinary YAML; Jinja-containing files protected |

Language definitions are small tables under `lua/languages/`. Shared LSP
activation/keybindings live in `config/lsp.lua`, resolution/provisioning in
`config/tools.lua`, classification/guards in `config/language_files.lua`, and
formatting/linting in their respective configuration modules.

nvim-lspconfig supplies maintained server definitions, using native
`vim.lsp.config()`/`vim.lsp.enable()` instead of legacy setup calls. Mason is the
optional external-tool installer/UI. mason-lspconfig and mason-tool-installer
are not needed: activation and the curated explicit package list are already
owned here. No `ensure_installed` startup installer is configured.

LSP capabilities explicitly include cmp snippet support. Servers activate by
filetype/root only when their executable resolves, so missing tools produce no
repeated startup error. Roots use language markers or the file's directory;
Helm requires `Chart.yaml`. Installing tools later requires a restart or another
filetype activation; setup does not start every server unconditionally.

## Tools and provisioning

Resolution order is nearest project `.venv/bin`, `node_modules/.bin` or
`.tools/bin`, then inherited PATH, then this profile's Mason bin directory.
The resolver excludes the daily Neovim installation's tool directories.
Mason uses `PATH="skip"`, so installing a tool does not silently override a
working system/project version. Ansible commands may also resolve from the new
Mason ansible-lint virtual environment when no project/system CLI exists.
That environment is freshly installed, not copied from the stale live one.

`:LanguageTools` reports actual resolved paths and missing tools without
installing anything. `:LanguageToolsInstall [groups...]` refreshes the Mason
registry explicitly and installs missing packages for the requested groups.
No groups means all configured groups, including Python and Go. The five
infrastructure groups have this deduplicated tool set:

```
terraform-ls tflint yaml-language-server prettier helm-ls
bash-language-server shellcheck shfmt ansible-language-server ansible-lint
```

`:Mason` opens the package UI. With automatic registry refresh disabled, a new
checkout needs `:LanguageToolsInstall` or `:MasonUpdate` to populate the catalog.
Use the UI to review/reinstall/update tools deliberately. `LanguageToolsInstall`
skips already installed packages; it is not an automatic updater. Versioned
reinstallation is available with Mason's `:MasonInstall package@version` syntax.
The [tested tool manifest](language-tool-versions.json) records actual runtime
versions/npm metadata and Mason receipt source versions separately from plugin
pins. Future registry/package updates can change them.

Node/npm are prerequisites for the selected JS servers/Prettier; Python/venv/pip
are needed for Ansible tooling. Mason handles its package dependencies, not a
system Node/Python installation. Terraform/OpenTofu and the Helm CLI remain
externally managed. Nothing requires a global package install or admin rights
as part of ordinary editor startup. A failed installation is inspectable through
`:MasonLog`.

Mason packages, registries and configuration stay in `.profile/`. Package manager
caches, Go build paths, Ansible home/temp, Helm paths and TFLint plugin paths are
redirected into the candidate. HOME is preserved. Terraform's background update
check is disabled. The profile guards reject external/dangling symlink destinations.
These controls protect the development layout, not a sandbox around arbitrary
project executables or third-party servers. Project/system installations remain
external versioning dependencies. Mason's Python environment uses upstream's
venv behavior and is not claimed as a hermetic Python distribution.

## Filetypes, roots and diagnostics

`.sh` files use Neovim's `sh` filetype; both server and formatter/linter mappings
handle it. `bash` is also supported. Bash's embedded ShellCheck/shfmt integrations
are disabled, giving one owner for linting and formatting. zsh syntax highlighting
still uses the Bash parser as previously configured, but Bash lint/format/LSP are
not automatically applied to `zsh`.

Ansible role `tasks`, `handlers`, `defaults`, `vars`, and `meta` YAML files,
`playbook`/`playbooks` directories, and YAML containing a playbook `hosts:` key
are classified as `yaml.ansible`. The generic YAML client excludes that filetype.
The Ansible server's integrated ansible-lint is disabled; nvim-lint invokes it
with `--offline --format=pep8 --nocolor`. Linting does not automatically install
roles/collections. Project rules/configuration still determine its diagnostics.
The diagnostic adapter resolves relative output paths against the linter's cwd,
including filenames containing spaces. Ansible understands Jinja, so its linting
continues even when formatting is protected.

Helm templates are detected under the nearest chart's `templates/` directory,
including standalone/nested charts outside a `charts/` directory. Chart `.tpl`
files also use `helm`; unrelated `.tpl` files use `gotmpl`. Normal values files
remain ordinary YAML. The Helm client receives the resolved YAML-server path,
while a second generic YAML client does not attach to Helm templates.

Kubernetes schemas are associated with `*.k8s.yaml/yml` and files under
`k8s/` or `kubernetes/`. Generic schema-store catalog fetching is disabled;
schema modelines remain usable for project-specific/pinned Kubernetes versions.
Schema validation can fetch its selected remote schema; no cluster/API connection
is configured. Generic YAML syntax diagnostics are tested; Kubernetes schema
version-specific validation is not claimed as verified in this stage.

Terraform/OpenTofu use terraform-ls; `.tofu` files receive the Terraform filetype.
`.opentofu-version`/`.tofu-version` select the Tofu CLI, `.terraform-version`
selects Terraform, and an unmarked project prefers available Terraform then Tofu.
Missing an explicitly selected CLI does not silently switch vendors. The selected
binary is also passed as the server's initialization `terraform.path`. Formatter
routing is tested with recording executables; a real OpenTofu binary is absent,
so its full server compatibility is not asserted. No Terraform initialization,
provider/plugin download or experimental validate-on-save is enabled.

TFLint runs once through nvim-lint, in the current module directory with a literal
filename filter and discovered `.tflint.hcl`. There is no second TFLint LSP or
recursive workspace sweep. Line/column positions are converted to Neovim's
zero-based coordinates. Additional TFLint rule plugins need explicit setup;
the editor never runs `tflint --init` automatically.

Linting runs on file read/save and with `Space l`. Disk-based linters require a
saved file; ShellCheck consumes current buffer text over stdin. This avoids the
old filename-escaping problem. Missing linters are quiet automatically and
explained on manual invocation.

## Formatting policy

Conform is the single save/manual formatting coordinator. Formatting is enabled
by default for this stage's configured filetypes when the selected CLI is
available. The save timeout is 1.5 seconds. LSP formatting capabilities/fallback
are disabled for these clients to prevent competing formatting paths. Project
Prettier configuration/ignore files and shfmt's EditorConfig behavior are retained.
Save continues if an optional formatter is absent or fails.

`Space mp` formats the file or current visual range. The same eligibility policy
applies to save and manual paths:

- `:FormatDisable` / `:FormatEnable` toggle this buffer; `!` toggles the global switch.
- A `.nvim-noformat` marker found above the file disables project formatting.
- Special/nonmodifiable/unnamed buffers are excluded.
- Helm, gotmpl, Jinja, `.tpl`, `.j2` and chart template paths are protected.
- YAML containing `{{`, `{%` or `{#` is protected, including quoted Ansible Jinja.

The template guard is deliberately conservative: a safe quoted expression or
literal containing those delimiters can also skip formatting. It prevents
Prettier from rewriting Go/Jinja templates, even after a user forces `filetype=yaml`.
Project opt-outs apply to manual formatting too. Direct Conform use still sees
the formatter-level condition, not only the save callback.

Python and Go formatting is documented in the [follow-up stage](python-go.md).
Lua/JSON formatting remains upcoming. Unsupported filetypes save normally.

## Existing keys

| Key | Behavior |
|---|---|
| `gR`, `gi`, `gt` | Existing Telescope reference/implementation/type-definition pickers |
| `gD`, `gd`, `K` | Declaration, definition, hover |
| `Space ca` / `Space rn` | Code actions (normal/visual) / rename |
| `Space D`, `Space d`, `[d`, `]d` | Existing diagnostic workflows |
| `Space rs` | Restart attached clients and reattach their buffers |
| `Space mp` / `Space l` | Manual format/range format / lint |

Server restart uses current native client/buffer APIs and a bounded shutdown
wait with forced stop fallback. It does not rely on a deprecated `LspRestart`
command. Picker/diagnostic bindings from earlier stages are retained.

## Validation

`python3 scripts/test-foundation.py --navigation --completion --syntax --languages`
runs the combined copied-profile suite, with no real language tools provisioned.
It checks eleven bootstrap/offline/missing-tool/profile-guard scenarios and the
existing core, completion, syntax, explorer and Git workflows. Language policy
fixtures test tool precedence, explicit-only provisioning, vendor selection,
opt-outs/template guards, missing/failed formatters, relative lint paths and
diagnostic coordinates. See [combined results](language-test-results.json).

`python3 scripts/test-languages.py` uses the real installed tools against disposable
files under `.profile/`. It exercises all five real servers, Bash definition
lookup/restart, YAML syntax diagnostics, Ansible module hover/lint, Terraform
completion/lint, actual save formatting, visual range formatting, project ignores,
Helm/Jinja protection and source ownership. See [real results](language-real-results.json).
On macOS, run with normal filesystem permissions: the restricted automation
sandbox can reject server file watchers with EMFILE. The successful real run
had no such watcher errors. Live configuration hashes were unchanged.

A one-off install-validation helper originally wrote its report from a fast
callback, preventing its quit step after successful installation. That helper
was fixed to schedule callbacks, report errors, and exit on success/failure or
timeout; all three exit paths were verified. Maintained real tests likewise have
both an editor deadline and parent-process timeout. A LazyGit recording-test race
was also fixed to wait for all argument lines, rather than mere file creation.

Tested on macOS arm64/Neovim 0.13. Linux/WSL2, real OpenTofu, provider-dependent
Terraform behavior, additional Ansible collections, and terminal visual acceptance
remain open. Earlier upstream nvim-cmp/Plenary deprecations remain separate.
The installed Ansible dependency stack also emits CLI deprecation warnings; its
lint output is parsed separately without globally suppressing warnings.

References: [Mason settings and UI](https://github.com/mason-org/mason.nvim),
[native LSP definitions](https://github.com/neovim/nvim-lspconfig),
[Conform](https://github.com/stevearc/conform.nvim),
[Terraform initialization settings](https://github.com/hashicorp/terraform-ls/blob/main/docs/SETTINGS.md),
[Bash server integrations](https://github.com/bash-lsp/bash-language-server/blob/main/server/src/config.ts).
