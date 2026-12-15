# Editor baseline

Inspected 14 December 2026. These describe the existing profile; they are not newly applied defaults. Source paths below are relative to the live configuration.

| Area | Existing behavior | Candidate consideration |
|---|---|---|
| Startup | init.lua loads core, Lazy and LSP modules | Neutral modules; separate tool installation from startup |
| Leader | Space; insert jk exits to normal | Preserve |
| Numbering | Absolute and relative line numbers | Preserve unless a context overrides |
| Indentation | Two spaces, expandtab, autoindent | Preserve base behavior; language/project policies may override, especially Go |
| Wrapping | Off | Preserve initially |
| Search | ignorecase plus smartcase | Preserve |
| Appearance | True color, dark background, signcolumn always; cursorline; column 80 | Keep familiar defaults and OneDark first |
| Whitespace | Visible tabs/trailing spaces/nonbreaking spaces | Preserve |
| Clipboard | unnamedplus | Provider availability differs by macOS/Linux/WSL2; test without silently installing a provider |
| Splits | Open right and below | Preserve |
| Swap | Disabled | Preserve baseline pending discussion of recovery expectations |
| Command area | cmdheight=2 | Preserve initially; native command UI changes are a separate preference |
| Mode display | showmode=false, statusline owns mode display | Keep consistent if statusline changes |
| netrw | Tree-style listing set, then nvim-tree disables netrw/plugin | Native explorer trial would need to re-enable it |
| Mapping timeout | Which-key sets timeout=true, timeoutlen=500 | Review prefix ambiguities with real input |
| Diagnostics | Custom severity signs; floating/navigation actions on LspAttach | Preserve actions; keep diagnostics setup independent of whether a server attached |
| Yank | TextYankPost calls vim.highlight.on_yank | Isolated test reproduced deprecated vim.highlight and on_yank paths; vim.hl.hl_op produced no such warnings |
| Formatting | Automatic save formatting plus manual Space-mp | Confirmed: preserve formatting on save and Space-mp; respect project policy and repair Helm guard |
| Lint | BufEnter, BufWritePost, InsertLeave and Space-l | Define per-language producers and consider duplicate diagnostics/workload |
| Sessions | Auto-session with manual save/restore keys, restore disabled through a legacy option shim | Preserve exclusions and candidate-only storage; confirm desired session behavior |

The pinned Auto-session code still translates auto_restore_enabled and auto_session_suppress_dirs to current option names; those names alone are not proof of broken behavior. The pinned Conform code similarly retains lsp_fallback compatibility. New code should use current APIs, while the audit distinguishes deprecated spelling from actual failure.

The existing after/lsp overrides configure Lua globals/library/hints/codelens, Ruff root markers, Clangd indexing/compile-command/query-driver arguments, and empty Remark settings. These are intentional source evidence to revisit in their language modules. C and C++ ftplugins set a global disable_auto_lsp variable with no consuming code found in the live source. Java's ftplugin fails a syntax-only load; its separate jdtls setup module is absent from the installed plugin.

The live parser ensure list contains JSON, JavaScript, TypeScript, TSX, YAML, HTML, CSS, Prisma, Markdown/inline, Svelte, GraphQL, Bash, Lua, Vim, Dockerfile, gitignore, query, vimdoc and C. It does not cover several prioritized workflows, including Terraform, Python and Go. Parser/tool versions and new language behavior must be recorded during isolated implementation, not inferred from plugin pins.

[Targeted results](targeted-check-results.json), [keymap audit](keybinding-audit.md) and [tool inventory](external-tools.md) provide supporting evidence. Full interactive behavior remains unverified.
