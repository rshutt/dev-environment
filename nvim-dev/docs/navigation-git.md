# Navigation and Git

This stage restores the file explorer, Telescope and existing Git workflows in
the development profile. Restart with `scripts/nvim-dev`; no cutover or changes
to the daily Neovim profile are required.

## Packages and loading

The candidate lock now contains 13 packages: Lazy, OneDark, nvim-tree,
nvim-web-devicons, Telescope, telescope-fzf-native, Plenary, todo-comments,
Nerdy, Gitsigns, Fugitive, lazygit.nvim and vim-tmux-navigator. The 11 additions
start from the audited live revisions, not an untested bulk upgrade. Dependencies
are explicit; loading remains at startup.

Nerdy is configured directly for Telescope and its extension loads after
Telescope setup. It needs no Dressing dependency in this configuration. The
archived Dressing plugin is not installed. Telescope and TODO search still need
the audited Plenary revision; it remains a contained dependency.

The modules are `plugins/navigation.lua`, `plugins/git.lua`,
`config/explorer.lua`, `config/pickers.lua` and `config/git.lua`. They use ordinary
Lua setup functions; Git buffer attachment explicitly receives its buffer number.

## Preserved keys

Space remains the leader. Existing keys retain their intended actions; fixes to
API calls and command construction do not introduce a new key scheme.

| Keys | Action and context |
|---|---|
| Space-ee / Space-ef | Toggle tree / toggle tree focused on current file |
| Space-ec / Space-er | Collapse / refresh tree |
| Space-ff / Space-fr / Space-fb | Files in cwd / recent files / open buffers |
| Space-fs / Space-fc | Live project grep / word under cursor |
| Space-fh / Space-ft / Space-fn | Help tags / TODO search / glyph picker |
| Ctrl-j / Ctrl-k | Next / previous result in picker insert mode |
| Ctrl-q | Send selected picker entries to quickfix and open it |
| Space-D | Diagnostics for the current buffer, now also usable without LSP |
| ]t / [t | Next / previous TODO marker |
| gR / gi / gt | References / implementations / type definitions, installed buffer-locally on LspAttach |
| ]h / [h | Next / previous hunk in Git-attached buffers |
| Space-hs / Space-hr | Stage / reset hunk, including visual selections |
| Space-hS / Space-hR | Stage / reset buffer |
| Space-hu | Undo last staged hunk |
| Space-hp / Space-hb / Space-hB | Preview / full blame / toggle line blame |
| Space-hd / Space-hD | Diff against index / previous revision |
| ih | Hunk textobject in visual/operator-pending modes |
| Space-gd | Fugitive vertical diff, including conflict views |
| gdh / gdl | Get current diff chunk from index side 2 / side 3, then move to next chunk |
| Space-gr | Continue rebase using Fugitive's normal commit-message workflow |
| Space-gw | Fugitive write and stage; it does not commit or push |
| Space-gs | Fugitive status, preserving the existing status-window sizing |
| Space-lg | LazyGit, if its optional executable is available |
| Ctrl-h/j/k/l and Ctrl-backslash | Split/tmux navigation, with tree/picker-local overrides retained |

The existing gd versus gdh/gdl prefix interaction remains when LSP navigation
is restored in the language stage. No keys were moved without discussion.
Merge-side bindings act on diff chunks; a conflict can span several chunks and
may legitimately need multiple choices. Index sides are described numerically
because their “ours/theirs” interpretation varies by Git operation.

## Explorer and picker behavior

The explorer keeps width 35, indent markers, folder arrows, disabled window
picker, and visibility of Git-ignored files. The old git.ignore option is
expressed through the supported filters.git_ignored setting. netrw is disabled
before loading plugins, so redundant netrw hijacking is disabled too. Existing
tree-local mappings remain the plugin defaults.

Only .DS_Store and this checkout's own .profile/.audit-work trees are filtered.
An unrelated project's .profile is not globally hidden by that rule. The tree
does not automatically open just because Neovim starts; use Space-ee.

File search stays relative to the current working directory. With no rg/fd,
Git projects use git ls-files to preserve ignored-file behavior. Other paths
can use Telescope's system find fallback. Text/TODO search reports a missing
ripgrep dependency without opening a broken picker. Buffer/help/glyph pickers
remain available.

The fzf sorter has a checked optional build. If build tools are missing, make
fails, or its compiled library is absent, Telescope keeps its Lua sorter. No
fzf executable is required for telescope-fzf-native itself.

## Git and tool boundaries

No external tool is automatically installed. Git is required for plugin setup
and these workflows. rg enables text/TODO searches. fd and make/compiler are
optional. LazyGit is absent from the inspected PATH, so the actual frontend UI
could not be accepted; Space-lg gives a clear message instead.

Space-lg creates a development-only config inside the profile and passes it to
lazygit.nvim. Its temporary child CONFIG_DIR override also isolates LazyGit's
legacy state/config discovery, then restores the parent editor's environment.
A recording executable verifies that the real plugin launch receives that
directory and config path. It does not substitute for testing a real LazyGit UI.

The Gitsigns last-stage undo API is deprecated in its documentation, but retained
at the audited revision to preserve Space-hu semantics; simply toggling the
cursor hunk would change the behavior. Hunk navigation uses nav_hunk rather than
the deprecated next_hunk/prev_hunk APIs. Fugitive merge mappings omit an extra
trailing Enter from the old source.

## Verification and limits

`python3 scripts/test-foundation.py --navigation` passed 11 scenarios: fresh
bootstrap, offline startup, missing optional tools, missing native binary,
fresh bootstrap without build tools, offline first-bootstrap recovery, failed
Git bootstrap, two invalid-lock cases, and two escaping-symlink checks. Full
scenarios include 46 core assertions, 56–64 explorer/picker assertions and 66 Git
workflow assertions each. Separate picker and Git editor processes avoid
artificial input-mode queues in the headless harness.

The tests open/select files, verify gitignore behavior, exercise recent/buffer/
help/glyph/diagnostic pickers, perform text and TODO search, send selected entries
to quickfix, test the LSP mapping event, manipulate real hunks and indexes, open
status/diffs, retrieve conflict chunks and finish a rebase. The headless rebase
uses a fixture-only core.editor=true override; interactive commit-message editing
is not claimed as verified. All Git mutations are confined to disposable repos.

A terminal UI smoke test verified the width-35 explorer, filesystem-triggered
refresh after creating a file, a Telescope result list and Fugitive's status
window with one attached terminal UI. It produced no messages/errors. Sandbox
headless tests cannot use macOS filesystem watchers and may report EMFILE; the
terminal watcher check was run outside that restriction and passed. WezTerm-
specific visual/key acceptance, real LSP server responses, actual tmux pane
crossing, Linux/WSL2 and the real LazyGit frontend remain untested.

Evidence: [integration results](navigation-test-results.json),
[terminal UI results](navigation-ui-results.json) and
[actual profile/version/health results](navigation-profile-results.json).

## Known upstream health warning

Lazy's health check passes. vim.deprecated records one upstream vim.F.if_nil
warning from Plenary's logging code, used by pinned Telescope. Ordinary startup
and picker/Git tests pass. No permanent global alias, suppressed deprecation
report or modification to the live plugin is used. Moving off that dependency
remains a separate compatibility migration, as identified in the audit.

Completion, the supported Tree-sitter/textobjects migration, language activation,
tool provisioning and formatting on save remain the next stages. LSP picker
keys are ready on attach, but this stage installs or starts no language server.
