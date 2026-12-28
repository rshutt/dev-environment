# Python and Go

Added on `codex/neovim-python-and-go` from the infrastructure merge. The same
28 plugins are locked; this stage adds language policy and six optional tools.

| Language | Navigation and diagnostics | Save/manual formatting |
|---|---|---|
| Python | Pyright for types, completion, navigation and hover; Ruff for lint and code actions | Existing isort → Black |
| Go | gopls for completion, navigation and diagnostics | goimports |

Use `:LanguageToolsInstall python go` for explicit Mason installation of
`pyright`, `ruff`, `isort`, `black`, `gopls`, and `goimports`. Restart afterward.
The development profile on this machine already has all six packages. `:Mason`
manages them; `:LanguageTools` shows the executables actually selected. Project
tools take priority, then usable PATH tools, then the candidate's Mason bin.
Startup does not provision packages. Pyright needs Node; gopls/goimports work
with an available Go SDK. No changes to the plugin lockfile are needed.

## Python

Pyright uses a resolved project `.venv` interpreter when available, otherwise
the inherited Python path. Existing project Pyright configuration remains in
effect. Real tests resolve a package available only in the fixture venv.
Pyright checks types in open files; Ruff owns overlapping unused/undefined-name
lint. Ruff's hover and import organizer are disabled so Pyright and isort retain
their respective roles. Ruff syntax diagnostics are disabled in favor of
Pyright's syntax analysis. Ruff lint fixes remain explicit code actions, not a
save step. Pylint is not enabled by default; project-specific rules can be
reviewed separately if a project needs them.

Conform runs isort before Black and respects existing project settings. A
project may keep its own isort/Black versions. Missing optional stages do not
block a save. Python has a four-second combined formatting timeout (save and
manual); a cold Black start exceeded the earlier 1.5-second budget. Other
languages keep 1.5 seconds. Formatter failures warn and leave saves available,
including later saves; the shared callback avoids a queued error interrupting
the next write. The shared buffer/global/project opt-outs remain in effect.

## Go

gopls attaches to `go`, `gomod`, and `gowork` buffers. `go.work` takes priority
over a nested `go.mod`; otherwise the module or file directory is used. Generic
Go templates and Helm keep their existing behavior. goimports formats Go
source and adds/removes imports on save and manual format; there is no separate
Go lint server or LSP formatting pass. Runtime Go commands use
`GOTOOLCHAIN=local`, so editing a project does not auto-install a newer SDK.

The earlier PATH entries for gopls and goimports on this machine are Intel
Mach-O binaries and fail to start in the native Apple Silicon environment.
The resolver skips Intel-only tools on native arm64 macOS, and selects the
installed native Mason fallback here. It also skips executable scripts whose
absolute shebang interpreter is missing. Existing PATH entries and binaries
were left untouched. Supported tool caches (Go build/modules, gopls, Ruff,
Black, Python bytecode) are directed into the candidate profile.

## Keys and verification

Existing `<leader>mp`, LSP navigation/hover/rename/restart, and completion keys
are unchanged. `<leader>l` requests diagnostics from attached pull-based
providers, such as Ruff. For push-based servers it explains the normal refresh
behavior. There is no duplicate CLI lint job for Python or Go. Completion
acceptances remain counted by source using the existing metrics.

`python3 scripts/test-languages.py --python-go` performs real attachment,
definitions, hover and completion requests, type/lint diagnostics, Python
formatter order/configuration and idempotence, project venv import resolution,
Go workspace selection and import changes. See [41 real checks](python-go-real-results.json)
and [installed/active tool versions](python-go-tool-versions.json). Tool
receipts and active versions differ when PATH supplies a working tool.

The [combined regression report](language-test-results.json) includes the
controlled PATH policy checks, stale launcher/native fallback cases, failed save
followed by successful formatting, and eleven startup/workflow scenarios. The
separate [infrastructure real checks](language-real-results.json) also passed.
Tests use disposable files and bounded editor lifetimes. The daily Neovim
configuration hashes were unchanged. Tested on macOS arm64/Neovim 0.13;
Linux/WSL2 and other environment managers were not exercised.

References: [Ruff editor roles/settings](https://docs.astral.sh/ruff/editors/setup/),
[Pyright settings](https://github.com/microsoft/pyright/blob/main/docs/settings.md),
[gopls](https://go.dev/gopls/), and [goimports](https://pkg.go.dev/golang.org/x/tools/cmd/goimports).
