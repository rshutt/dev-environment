# Syntax and textobjects

Implemented 16 December 2026 on `codex/neovim-treesitter`, from updated main
after the status-bar merge. The candidate has 24 locked plugins.

## Architecture

The supported `main` branches of nvim-treesitter and
nvim-treesitter-textobjects replace the frozen legacy `master` interfaces.
Their pinned revisions are in `lazy-lock.json`; both load at startup. The old
`nvim-treesitter.configs` setup is gone. The live textobjects module also used an
invalid singular module name and had no lazy-loading trigger; this stage
restores its declared behavior rather than claiming all of it previously worked.

Native `vim.treesitter.start()` enables highlighting when a parser is available.
Native Neovim 0.13 `vim.treesitter.select()` handles incremental node selection;
no extra selection plugin or custom node-history implementation is needed.
Textobjects use their supported standalone select/swap/move modules. All related
buffer mappings are removed and reattached when filetype changes. Without a
parser, normal editing and regex syntax remain available without warnings or
automatic installation. Existing ftplugin indentation is retained; the new
experimental Tree-sitter indentation is not enabled. Fold opening/closing policy
is unchanged; `]z` moves to a fold query match without enabling foldexpr.

`config/syntax.lua` owns highlighting, node selection and explicit parser setup.
`config/textobjects.lua` owns syntax selections/swaps/motions/repeats.
`queries/ecma/textobjects.scm` provides the property captures referenced by the
old configuration, whose custom file was missing. JavaScript and TypeScript
inherit this query; JavaScript is tested, TypeScript parser installation remains
optional. The old scope mapping queried `@scope`; it now queries `@local.scope`.

## Preserved keys

| Key | Behavior |
|---|---|
| Ctrl-Space (normal/visual) | Start/expand node selection; count supported |
| Backspace (visual) | Shrink node selection |
| `a=` / `i=` / `l=` / `r=` | Assignment outer/inner/left/right |
| `a:` / `i:` / `l:` / `r:` | Object property outer/inner/left/right |
| `aa` / `ia` | Argument/parameter outer/inner |
| `ai` / `ii`, `al` / `il` | Conditional and loop outer/inner |
| `af` / `if`, `am` / `im`, `ac` / `ic` | Call, function definition and class outer/inner |
| `Space na` / `Space pa` | Swap argument with next/previous |
| `Space n:` / `Space p:` | Swap property with next/previous |
| `Space nm` / `Space pm` | Swap function with next/previous |
| `]f/m/c/i/l` and `[f/m/c/i/l` | Next/previous start of call/function/class/conditional/loop |
| `]F/M/C/I/L` and `[F/M/C/I/L` | Next/previous end of the same objects |
| `]s` / `]z` | Next scope/fold query match |
| `;` / `,` | Repeat last syntax or character motion / opposite direction |
| `f` / `F` / `t` / `T` | Native character find with repeat integration |

Selections work in visual and operator-pending modes: e.g. `yia` yanks an
argument, `dam` deletes a function. Lookahead is enabled as declared in the old
setup; selections remain characterwise by default. Query support varies by
language, so a key without a matching capture is a no-op. Scope/fold navigation
likewise depends on those query groups. The repeat direction follows Vim's
last-motion direction. Character-find mappings use the current expression API
and preserve counts/operator behavior. Native filetype mappings are not globally
disabled. In diff windows, `]c`/`[c` retain native diff navigation so Fugitive's
conflict-resolution keys continue to advance correctly.

## Explicit parser setup

`:TSSetup` installs this priority baseline:

```
lua vim vimdoc query bash python go gomod gowork hcl terraform
yaml helm gotmpl dockerfile json markdown markdown_inline javascript
```

Ansible uses YAML, Terraform/OpenTofu uses the Terraform/HCL dialects, and shell
`sh`/`zsh` uses Bash as in the original configuration. Full zsh grammar coverage
is not claimed. Helm/gotmpl parsers are available for those filetypes; automatic
chart-aware Helm filetype detection is deferred to language setup. Plain chart
YAML files are not automatically reclassified in this stage. Formatting and
language-server ownership are also deferred.

`:TSSetup python go` installs a subset. Additional audited languages remain
available explicitly, e.g. `:TSSetup typescript tsx html css svelte graphql c`.
They are not claimed as tested by this baseline.

Prerequisites are Tree-sitter CLI >=0.26.1, a C compiler, curl and tar. Use a
package manager or user-owned tool path explicitly; ordinary startup does not
install these tools. Parser source downloads and builds only happen on explicit
setup/update commands. No `build=:TSUpdate` hook or file-open installer is used.
The setup command limits parallel builds to four and validates requested names
and destination paths before calling the upstream installer.

During development, a checksum-verified macOS arm64 CLI 0.27.3 was downloaded to
ignored `.audit-work/tools/` for the explicit build/checks. It is not added to
the launcher's PATH or installed system-wide. The already-built development
parsers work without that CLI on PATH. Future setup/update still requires an
explicitly available CLI; this is separate from Mason's planned optional
language-server provisioning.

Parsers, revision records and queries are under
`.profile/data/nvim-dev/site/{parser,parser-info,queries}`. Cache/build files are
also inside the profile. Profile/destination checks reject paths resolving
outside the checkout, including symlinks. These guards are not a sandbox for
arbitrary plugin commands or third-party code.

## Upgrades and rollback

The syntax plugin pin defines compatible parser revisions and queries. After
updating either syntax plugin in Lazy, explicitly run `:TSSetup!` for the
baseline, or `:TSUpdate` for all installed parsers, then restart. Replacing a
parser file does not replace a shared library already loaded by an editor.
For rollback, restore the previous plugin lockfile, run `:Lazy restore`, rebuild
the matching parsers with `:TSSetup!`, and restart. Offline use works once the
matching plugins/parsers are installed; a rebuild needs source/network access.

The [build manifest](parser-build-results.json) records all 19 parser revisions,
source repositories, binary hashes, CLI and compiler used on macOS arm64.
The two extra installer dependencies `ecma` and `jsx` supply query files rather
than parser binaries. Generated binaries are ignored and are not portable or
covered by the plugin lockfile alone.

## Validation and limits

`python3 scripts/test-foundation.py --navigation --completion --syntax` uses
copied plugin checkouts and materialized parser/query fixtures. A fresh profile
first exercises missing parsers, then copied baseline parsers enable the full
syntax suite on offline and missing-tool starts. Checks cover parsing,
highlighting, query compilation, unchanged indentation, incremental selection,
argument and property swaps, exact operator selections, motion/repeat behavior,
scope/fold movement, diff navigation and buffer filetype changes. The existing
completion, explorer and Git suites run in separate processes, alongside
bootstrap/profile-guard failures. No language servers are installed or started.
See [combined results](syntax-test-results.json).

Tested on Neovim 0.13/macOS arm64. Terminal Ctrl-Space encoding, Linux/WSL2,
every language/capture combination, and automatic Helm detection remain open.
Native incremental selection can choose a different tree boundary than the old
legacy selection implementation; the expand/shrink keys and intent are retained.
Known nvim-cmp documentation and Plenary health deprecations from earlier stages
remain separate upstream issues.

References: [installer main documentation](https://github.com/nvim-treesitter/nvim-treesitter/blob/194492ac65136f5ad94e1815624cc8c2c59851c1/README.md),
[textobjects main API](https://github.com/nvim-treesitter/nvim-treesitter-textobjects/blob/5c7b0263797dfd1bd6202f2b219f3b53a80b2187/README.md),
and local `:help vim.treesitter.select()`.
