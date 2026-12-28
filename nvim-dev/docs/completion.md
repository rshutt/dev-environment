# Completion and snippets

Implemented 16 December 2026 on `codex/neovim-completion-and-snippets-part3`.
This adds eight audited packages to the navigation checkpoint, for 21 locked
packages total. All use simple startup loading. The live installation is unchanged.

## Packages and behavior

nvim-cmp provides the menu. Its sources are cmp-nvim-lsp, cmp_luasnip, cmp-buffer
and cmp-path, in the same order as the live configuration. LuaSnip expands both
library snippets and language-server snippet completions. friendly-snippets
supplies the existing VS Code snippet library; lspkind supplies menu icons.
The eight pins match the previously audited live revisions; LuaSnip is v2.5.0.

`config/completion.lua` contains behavior, `plugins/completion.lua` declares
dependencies, and `config/completion_stats.lua` handles local metrics. There is
no custom snippet library. No language server is installed or activated here.
The wildcard native LSP configuration explicitly advertises cmp's capabilities
to future enabled servers; a server can still override capabilities deliberately.

| Key | Behavior |
|---|---|
| Ctrl-Space | Open completion |
| Ctrl-j / Ctrl-k | Next / previous suggestion |
| Enter | Accept explicitly selected suggestion; ordinary newline otherwise |
| Ctrl-e | Dismiss completion |
| Ctrl-b / Ctrl-f | Scroll documentation backward / forward |
| Tab / Shift-Tab | Next / previous active snippet placeholder, in insert/select mode |

Tab does not expand a matching trigger or select a completion item. Snippet
expansion stays on completion acceptance. Outside a locally active snippet,
Tab/Shift-Tab falls back to the existing editor behavior. History is disabled,
so jumping does not resurrect snippets from earlier edits. Cursor movement and
text deletion checks retire snippets when their region is left or deleted.
The existing insert `jk` escape remains. Autopairs is not restored in this stage.

Basic expansion and placeholder movement need no external tools. LuaSnip's
optional regex dependencies are excluded from automatic submodule downloads.
`:CompletionBuildRegex` explicitly runs the upstream `make install_jsregexp`
inside the candidate's LuaSnip directory. It may fetch submodules and requires
make plus a C compiler. Failure reports a warning; basic snippets remain usable.
Restart after a successful build. Plugin updates may require rebuilding it.

## Local source counts

`:CompletionStats` reports cumulative accepted selections and percentages.
`:CompletionStatsReset` truncates the shared record immediately; subsequent
acceptances in any open development editor start counting again.

The record is `stdpath("state")/completion-metrics/accepted-sources.log`, inside
ignored `.profile/state/nvim-dev/`. Each confirmed completion appends one source
name: `nvim_lsp`, `luasnip`, `buffer`, `path`, or `other`. Only those fixed names
can be written. Unknown future sources are aggregated as `other`. There is no
selected text, code, filename, project, timestamp, server identity or network
transmission. Counts span projects and editor restarts within this profile.
Opening the menu, navigating it and aborting do not count. A server's snippet
counts once as `nvim_lsp`; expansion through LuaSnip is not a second selection.

Short append operations avoid overwriting totals from concurrent editors.
Reports read the record on demand; it grows roughly 5–9 bytes per selection
and can be cleared with the reset command. Malformed lines are ignored.
File access failures warn once per session without interrupting editing.
Metrics directory/file symlinks are rejected. This is a usability measure,
not a sandbox for arbitrary third-party plugin code.

These metrics measure accepted source selections, not suggestion exposure,
time saved, correctness, or whether the inserted completion was later undone.
They do not automatically reorder or remove sources.

## Validation and limits

Run `python3 scripts/test-foundation.py --navigation --completion`.
The [machine-readable results](completion-test-results.json) cover real editor
input and actual cmp confirmation events in copied profiles: snippet acceptance,
Tab/Shift-Tab in insert/select mode, placeholder replacement, normal Tab
indentation, buffer/path acceptance, aborted completion, source-only persistence,
reset, listener setup repetition, and a metrics path failure. A synthetic cmp
source provides an LSP-style snippet response; this verifies expansion and
attribution without claiming a real server connection. Two independent editors
append counts concurrently and another startup reads the combined total.
The existing core/navigation/Git and bootstrap failure checks also run, with
installed offline startup and missing optional tools. Tests never record usage
in the actual candidate's metrics file.

Tested on macOS arm64, Neovim 0.13. Linux/WSL2, terminal-specific Ctrl-Space
encoding and a real language server remain unverified. Compiler-backed regex
transformations are optional and are not part of the basic acceptance suite.
The pinned nvim-cmp documentation popup calls deprecated
`vim.lsp.util.stylize_markdown`; Neovim warns on first display. The popup works
on 0.13. No global compatibility shim or warning suppression is installed.
The previously documented Plenary `vim.F.if_nil` health warning also remains.

Upstream references: [cmp configuration and events](https://github.com/hrsh7th/nvim-cmp/blob/fe29aba4117227a6df637bc41e4b4fb4e98864a0/doc/cmp.txt),
[LuaSnip APIs and optional regex support](https://github.com/L3MON4D3/LuaSnip/blob/642b0c595e11608b4c18219e93b88d7637af27bc/doc/luasnip.txt).
