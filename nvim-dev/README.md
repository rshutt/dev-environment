# Neovim Configuration

Neovim configuration being rebuilt for macOS, Linux and WSL2. The foundation
currently targets Neovim 0.13 and has been tested on macOS arm64.

## Development

    ./scripts/nvim-dev

Run the launcher from a checkout named `nvim-dev`, or invoke the script by its
full path or a symlink in ~/bin from another directory. It resolves symlinks
before finding the checkout. It sets `NVIM_APPNAME=nvim-dev` and redirects
data, state and caches to ignored `.profile/` inside this repository. Use it
instead of plain `NVIM_APPNAME=nvim-dev nvim` while development must stay inside
the checkout. Existing profile paths that escape through symlinks are rejected.

The candidate includes core editing, OneDark, Lazy's management UI, nvim-tree,
Telescope and the existing Git workflows. Restart the development editor after
updating the configuration. Your regular `~/.config/nvim` is still the daily
profile. Completion, snippets and supported Tree-sitter highlighting/textobjects
are available. Terraform/OpenTofu, YAML/Helm, Bash, Ansible, Python and Go have
language configuration, diagnostics and protected formatting on save.

First launch needs Git and network access to install the revisions recorded
in `lazy-lock.json`. Later startup uses installed checkouts without checking for
updates. A failed manager bootstrap reports the error and leaves core editing
available; retry the launcher after resolving it.

## Editing and UI

Automatic pairs work with the completion menu. Use `ys`, `ds`, and `cs` for
surrounds, `s`, `ss`, and `S` for register-based substitution, and `gc` or
`gb` for line or block comments. Bufferline displays tab pages. Which-key
shows available keys after a prefix, and indent guides use `┊`.

Trouble uses `Space xx` for diagnostics, `Space xX` for current-buffer
diagnostics, `Space cs` for symbols, and `Space cl` for LSP results.
`Space xL` and `Space xQ` open the location and quickfix lists.

`Space sm` maximizes the current split and restores its layout on the next
press. The dashboard opens when starting without a file. Use `Space ws` to
save a session for the working directory and `Space wr` to restore it.
HTML tags close and rename in pairs when the HTML parser is installed
with `:TSSetup html`.

## Navigation and Git

| Key | Action |
|---|---|
| `Space ee` / `Space ef` | Toggle explorer / reveal current file |
| `Space ff` / `Space fr` / `Space fb` | Find files / recent files / buffers |
| `Space fs` / `Space fc` | Search project text / word under cursor |
| `Space fh` / `Space ft` / `Space fn` | Help / TODOs / glyphs |
| `Space gs` / `Space gd` / `Space gw` | Git status / diff / save and stage |
| `]h` / `[h` | Next / previous hunk |
| `Space hs` / `Space hr` / `Space hu` | Stage / reset / undo last staged hunk |
| `gdh` / `gdl` | Get merge chunk from index side 2 / side 3 |
| `Space gr` / `Space lg` | Continue rebase / optional LazyGit |

All existing keys in this stage are preserved, including visual hunk operations,
blame, parent diffs, TODO jumps and split/tmux navigation. See the
[complete stage mapping table](docs/navigation-git.md).

Git is required. Ripgrep (`rg`) enables text/TODO search; `fd` is optional. The
compiled Telescope sorter is optional and falls back to Lua if make/compiler or
its binary is absent. `Space lg` explains how to enable LazyGit when its optional
executable is missing. These external tools are never bulk-installed at startup.

## Language servers, linting and formatting

Restart the development editor after updating the configuration. Tools are
optional and resolve in this order: project environment, PATH, then isolated
Mason packages. Open `:LanguageTools` to see available/missing commands.

Explicit provisioning through Mason:

    :LanguageToolsInstall python go

Omit the groups to install tools for all configured languages. Use
`:LanguageToolsInstall docker json` for the Dockerfile and JSON servers or
`:LanguageToolsInstall lua` for LuaLS and StyLua.
Use `:LanguageToolsInstall markdown java c` for Markdown, Java, and C/C++.
The command refreshes Mason's registry and installs
missing packages. `:Mason` provides the package UI; `:MasonUpdate` refreshes its
catalog explicitly. Restart after installing tools. Ordinary startup never
installs or updates them. Terraform/OpenTofu and Helm CLIs remain externally
managed; Ansible's CLI can use the fresh ansible-lint environment.

Formatting on save is enabled for the configured filetypes when their tools are
available. Python keeps **isort → Black**. Go uses **goimports** for layout and
imports. Dockerfiles get completion and diagnostics. Compose files use the YAML
server and Prettier. JSON and JSONC get schema support through `$schema` and use
Prettier on save. Lua uses StyLua and picks up each project's formatter config.
LuaLS gets Neovim runtime types and LuaJIT settings when editing this checkout.
Markdown uses Marksman for links, markdownlint-cli2 for linting, and Prettier
for formatting. Java uses JDTLS with a separate workspace per project and
google-java-format as the default formatter. JDTLS needs a supported JDK on
PATH. `:LanguageToolsInstall java` provisions the formatter through Mason.
If the isolated Mason profile already has JDTLS, it is reused. Otherwise,
the command installs a pinned and checksum-verified Eclipse milestone inside
the development profile using Python 3.12+ and curl. Project and PATH installs
of JDTLS take precedence. C and C++ use clangd and clang-format.
Provide a compilation database or
`compile_flags.txt` for project-specific includes and compiler flags.
`Space mp` formats
manually or formats a visual range. `Space l` triggers linting. Helm/Go templates
and Jinja-containing YAML are protected on both formatting paths.

Use `:FormatDisable` / `:FormatEnable` for the current buffer, or append `!` for
the global switch. A project `.nvim-noformat` marker disables both save and
manual formatting. Existing formatter/project ignore configuration is respected.
Missing or failed optional formatters allow saving.

Existing LSP navigation, hover, rename, code-action and `Space rs` restart keys
are restored on attachment. See [infrastructure languages](docs/languages.md)
and [Python and Go](docs/python-go.md) for ownership and setup details.

## Syntax and textobjects

Syntax highlighting uses native Neovim Tree-sitter APIs, with the supported
installer and textobjects plugins. Ctrl-Space expands node selection;
Backspace shrinks it in visual mode. Your textobject selection, swap, movement
and repeat keys are restored. Ordinary indentation is retained.

Parser installation is explicit: `:TSSetup` installs the 19 priority parsers,
or use `:TSSetup python go` for a subset. It requires Tree-sitter CLI >=0.26.1,
a C compiler, curl and tar. Missing tools produce an explanation; normal startup
never downloads parsers. Parser files stay under ignored `.profile/`.
After updating either syntax plugin, run `:TSSetup!` to rebuild the baseline
(or `:TSUpdate` for all installed parsers), then restart. See
[syntax mappings, setup and validation](docs/syntax.md).

## Status bar

The existing lualine status bar is restored with OneDark styling: mode, Git
branch/diff, diagnostics and filename on the left; available Lazy updates,
encoding, file format, filetype, progress and cursor position on the right.
It uses one bar per split, as before. Customize it in
`lua/config/statusline.lua`. See [status bar details](docs/statusline.md).

## Completion and snippets

Ctrl-Space opens completion, Ctrl-j/Ctrl-k selects suggestions, Enter accepts
the selected item, and Ctrl-e dismisses the menu. Ctrl-b/Ctrl-f scroll
documentation. Tab/Shift-Tab moves forward/backward within an active snippet
in insert or select mode; otherwise normal key behavior applies.

`:CompletionStats` shows accepted selections by source, with totals and
percentages. `:CompletionStatsReset` clears these local counts across sessions.
Only source names are recorded under ignored `.profile/state/`; no code,
filenames, completion text or timestamps are stored or transmitted. LSP snippets
count as `nvim_lsp`, even when LuaSnip expands them.

Basic snippets need no compiler. Optional regex transformations can be built
explicitly with `:CompletionBuildRegex` (Git/network, make and C compiler may
be needed); restart after building or updating LuaSnip. See
[completion behavior and validation](docs/completion.md).

## Updates and recovery

Open `:Lazy` to inspect plugins. Use `:Lazy check` to review available changes
and `:Lazy update` to update deliberately. Restart, run the relevant checks and
review the `lazy-lock.json` diff before committing the change. Do not use an
automatic startup update operation.

For rollback, restore the previous lockfile from Git, run `:Lazy restore`, then
restart. The audited Lazy revision attempts fetches during restore, so treat it
as a network operation. A lockfile covers plugin revisions, not Neovim, parsers,
external tools or generated binaries. Returning to plain `nvim` still launches
the unchanged daily installation.

## Checks

    python3 scripts/test-foundation.py --navigation --completion --syntax --languages

With the HTML parser installed via `:TSSetup html`, run the dashboard, session,
split, and tag editing checks in a disposable checkout.

    python3 scripts/test-foundation.py --workflows
    python3 scripts/test-languages.py
    python3 scripts/test-languages.py --python-go

The syntax integration tests require the priority parsers to have been
explicitly built in the development profile first. Omit `--syntax` for checks
that do not need the parser fixtures.

The separate real-language check requires the selected tools to have been
installed explicitly. It operates only on disposable files under `.profile/`;
macOS sandboxed runs may need permission for language-server file watchers.

This uses copied checkouts, local Git sources and isolated paths under
`.audit-work/`. It exercises actual startup, offline startup, missing optional
tools, core actions, bootstrap failures, profile guards, actual picker results,
hunk/index operations and Git conflict/rebase fixtures. Git mutations occur only
in disposable repositories. See [navigation validation](docs/navigation-git.md)
and the [original foundation checkpoint](docs/foundation.md).

## Audit and design

- [Architecture proposal for discussion](docs/architecture-proposal.md)
- [Implemented foundation and validation](docs/foundation.md)
- [Navigation and Git: mappings, validation and limits](docs/navigation-git.md)
- [Completion, snippets and local source metrics](docs/completion.md)
- [Supported syntax and textobjects](docs/syntax.md)
- [Language servers, Mason, linting and formatting](docs/languages.md)
- [Python and Go: project tools, formatting and diagnostics](docs/python-go.md)
- [All 46 plugins: evidence and proposed actions](docs/plugin-audit.md)
- [Keybindings and before/after preservation plan](docs/keybinding-audit.md)
- [lazy.nvim versus vim.pack: experiments and recommendation](docs/plugin-manager-comparison.md)
- [External tools and language services](docs/external-tools.md)
- [Editor baseline](docs/editor-baseline.md)
- [Project handoff and acceptance criteria](../PROJECT_HANDOFF.md)

Audit scripts create disposable files under ignored `.audit-work/`, redirect all
writable Neovim standard paths there and use `NVIM_APPNAME=nvim-dev`. The source
and tool collectors inspect the live installation without starting it. The real
plugin bootstrap experiment intentionally contacts GitHub; the other behavior
checks use local fixtures or copied plugin code. See the manager report for
commands and validation limits.

Check launcher paths and profile containment without opening Neovim:

    python3 tests/test-launcher.py

## Plain fonts

Use text labels and simple separators with an ordinary monospaced font:

    ./scripts/nvim-dev --plain-fonts

The terminal launcher's plain-font mode passes this choice into Neovim through
DEV_ENV_PLAIN_FONTS=1. Without the option or environment setting, the existing
Nerd Font appearance is used. Colors and editing shortcuts work in both modes.

Verify both appearance modes with the isolated regression runner:

    python3 scripts/test-foundation.py --appearance
