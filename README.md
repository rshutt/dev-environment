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

The candidate includes core editing, OneDark, Lazy's management UI, nvim-tree,
Telescope and the existing Git workflows. Restart the development editor after
updating the configuration. Your regular `~/.config/nvim` is still the daily
profile. Completion and snippets are available; Tree-sitter migration, formatting on save and language/tool
setup remain upcoming stages.

First launch needs Git and network access to install the 22 revisions recorded
in `lazy-lock.json`. Later startup uses installed checkouts without checking for
updates. A failed manager bootstrap reports the error and leaves core editing
available; retry the launcher after resolving it.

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

    python3 scripts/test-foundation.py --navigation --completion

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
