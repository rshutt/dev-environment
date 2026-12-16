# Neovim Configuration

Neovim configuration being rebuilt for macOS, Linux and WSL2. The foundation
currently targets Neovim 0.13 and has been tested on macOS arm64.

## Development

    ./scripts/nvim-dev

Run the launcher from a checkout named `nvim-dev`, or invoke the script by its
full path from another directory. It sets `NVIM_APPNAME=nvim-dev` and redirects
data, state and caches to ignored `.profile/` inside this repository. Use it
instead of plain `NVIM_APPNAME=nvim-dev nvim` while development must stay inside
the checkout. Existing profile paths that escape through symlinks are rejected.

The minimal foundation includes core options, split/tab/editing keys, diagnostic
navigation, native yank highlighting, OneDark and Lazy's management UI. The
existing `~/.config/nvim` remains the daily profile. Navigation/Git plugins,
completion, Tree-sitter migration, formatting on save and language/tool setup
are the next stages; this foundation is not yet a daily-profile replacement.

First launch needs Git and network access to install the two revisions recorded
in `lazy-lock.json`. Later startup uses installed checkouts without checking for
updates. A failed manager bootstrap reports the error and leaves core editing
available; retry the launcher after resolving it.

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

## Foundation checks

    python3 scripts/test-foundation.py

This uses copied checkouts, local Git sources and isolated paths under
`.audit-work/`. It exercises actual startup, offline startup, missing optional
tools, core actions, bootstrap failures and profile guards. See
[foundation status and limitations](docs/foundation.md).

## Audit and design

- [Architecture proposal for discussion](docs/architecture-proposal.md)
- [Implemented foundation and validation](docs/foundation.md)
- [All 46 plugins: evidence and proposed actions](docs/plugin-audit.md)
- [Keybindings and before/after preservation plan](docs/keybinding-audit.md)
- [lazy.nvim versus vim.pack: experiments and recommendation](docs/plugin-manager-comparison.md)
- [External tools and language services](docs/external-tools.md)
- [Editor baseline](docs/editor-baseline.md)
- [Project handoff and acceptance criteria](PROJECT_HANDOFF.md)

Audit scripts create disposable files under ignored `.audit-work/`, redirect all
writable Neovim standard paths there and use `NVIM_APPNAME=nvim-dev`. The source
and tool collectors inspect the live installation without starting it. The real
plugin bootstrap experiment intentionally contacts GitHub; the other behavior
checks use local fixtures or copied plugin code. See the manager report for
commands and validation limits.
