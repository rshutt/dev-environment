# Keybinding audit and preservation plan

14 December 2026. Leader is **Space**. The before column records source declarations and pinned plugin defaults, not a live runtime map dump. The after column records preservation targets and the implemented core subset; navigation and Git mappings are restored; completion mappings are restored with new Tab/Shift-Tab snippet jumps; Tree-sitter selection/movement/swap/repeat keys are restored; remaining LSP, manual format and lint mappings are restored in the first language stage. Modes: n normal, i insert, x visual, v visual/select, o operator-pending, t terminal. Internal Plug mappings are retained in structured evidence but omitted from the user-key table.

## Conflicts and intentional overrides

| Keys | Scope | Finding / proposed handling |
|---|---|---|
| Space-d vs Space-da/dn/de/dt | LSP buffer versus global Doing | Prefix ambiguity; diagnostic action can wait for timeout. Preserve keys initially and demonstrate delay before remapping. |
| gd vs gdh/gdl | LSP buffer versus global Fugitive | Prefix ambiguity; gd may wait and merge bindings extend it. Discuss relocating merge-only actions to merge buffers. |
| s / ss / S | Global normal; s visual | Substitute replaces built-in substitute and change-line behavior. Retain deliberately; visual S belongs to Surround and has distinct mode. |
| gt / gi / gR / gD | LSP buffers | Replace built-in next-tab, insert-at-last-location and other g commands; preserve requested LSP workflow. |
| K, [d, ]d | LSP buffers | Explicit hover/diagnostic actions replace or specialize core behavior. Keep. |
| CR / BS | Insert, autopairs and completion | Order-sensitive insert mappings, not two independent actions. Test confirm select=false, newline and paired deletion. |
| C-Space | Insert completion versus normal/visual selection | Different modes; no direct collision. Terminal C-Space/C-@ encoding needs interactive verification. |
| C-k | Tree, picker insert and normal split navigation | Local tree information and picker override win over global tmux-up. Picker override also replaces default preview-right. Intentional scope difference. |
| C-q | Telescope insert | Existing override sends selected items; default sends all. Preserve selected behavior. |
| Space-l vs Space-lg | Normal global | Manual lint action prefixes LazyGit. Another prefix ambiguity; preserve initially and assess delay. |
| f/F/t/T and semicolon/comma | Declared textobject config | Restored with supported repeat APIs; character-find counts and operators tested. Class start keys retain native behavior in diff windows. |
| q, d, s, c and other edit keys | Dashboard, tree, Trouble, Doing | Context-local defaults intentionally differ. Do not classify these as global collisions. |

timeout=true and timeoutlen=500 are set by Which-key. Effective timeout behavior depends on exact scope and nowait. Buffer-local and global prefix interactions still require interactive confirmation; the live profile was not started.

## Before/after table

| Mode | Before key | Action | Scope / status | Source | After proposal |
|---|---|---|---|---|---|
| i | `jk` | Exit insert mode with jk | global | `lua/randall/core/keymaps.lua`:5 | Implemented in core/keymaps.lua; tf now handles literal filenames safely |
| n | `<leader>nh` | Clear search highlights | global | `lua/randall/core/keymaps.lua`:7 | Implemented in core/keymaps.lua; tf now handles literal filenames safely |
| n | `<leader>+` | Increment number | global | `lua/randall/core/keymaps.lua`:10 | Implemented in core/keymaps.lua; tf now handles literal filenames safely |
| n | `<leader>-` | Decrement number | global | `lua/randall/core/keymaps.lua`:11 | Implemented in core/keymaps.lua; tf now handles literal filenames safely |
| n | `<leader>sv` | Split window vertically | global | `lua/randall/core/keymaps.lua`:14 | Implemented in core/keymaps.lua; tf now handles literal filenames safely |
| n | `<leader>sh` | Split window horizontally | global | `lua/randall/core/keymaps.lua`:15 | Implemented in core/keymaps.lua; tf now handles literal filenames safely |
| n | `<leader>se` | Make splits equal size | global | `lua/randall/core/keymaps.lua`:16 | Implemented in core/keymaps.lua; tf now handles literal filenames safely |
| n | `<leader>sx` | Close current split | global | `lua/randall/core/keymaps.lua`:17 | Implemented in core/keymaps.lua; tf now handles literal filenames safely |
| n | `<leader>to` | Open new tab | global | `lua/randall/core/keymaps.lua`:19 | Implemented in core/keymaps.lua; tf now handles literal filenames safely |
| n | `<leader>tx` | Close current tab | global | `lua/randall/core/keymaps.lua`:20 | Implemented in core/keymaps.lua; tf now handles literal filenames safely |
| n | `<leader>tn` | Go to next tab | global | `lua/randall/core/keymaps.lua`:21 | Implemented in core/keymaps.lua; tf now handles literal filenames safely |
| n | `<leader>tp` | Go to previous tab | global | `lua/randall/core/keymaps.lua`:22 | Implemented in core/keymaps.lua; tf now handles literal filenames safely |
| n | `<leader>tf` | Open current buffer in new tab | global | `lua/randall/core/keymaps.lua`:23 | Implemented in core/keymaps.lua; tf now handles literal filenames safely |
| t | `<Esc><Esc>` | Exit terminal mode | global | `lua/randall/core/keymaps.lua`:26 | Implemented in core/keymaps.lua; tf now handles literal filenames safely |
| n | `<leader>da` | [D]oing: [A]dd | lazy key trigger | `lua/randall/plugins/adhd.lua` | Preserve intent; implementation pending |
| n | `<leader>dn` | [D]oing: Do[n]e | lazy key trigger | `lua/randall/plugins/adhd.lua` | Preserve intent; implementation pending |
| n | `<leader>de` | [D]oing: [E]dit | lazy key trigger | `lua/randall/plugins/adhd.lua` | Preserve intent; implementation pending |
| n | `<leader>dt` | [D]oing: [T]oggle | lazy key trigger | `lua/randall/plugins/adhd.lua` | Preserve intent; implementation pending |
| n | `<leader>wr` | Restore session for cwd | global | `lua/randall/plugins/auto-session.lua`:13 | Preserve intent; implementation pending |
| n | `<leader>ws` | Save session for auto session root dir | global | `lua/randall/plugins/auto-session.lua`:14 | Preserve intent; implementation pending |
| n,v | `<leader>mp` | Format file or range (in visual mode) | global | `lua/randall/plugins/formatting.lua`:48 | Restored through shared Conform policy, with save/manual opt-outs and template guards |
| n | `]h` | Next Hunk | Git-attached buffer | `lua/randall/plugins/gitsigns.lua`:9 | Restored in config/git.lua; LazyGit executable remains optional |
| n | `[h` | Prev Hunk | Git-attached buffer | `lua/randall/plugins/gitsigns.lua`:9 | Restored in config/git.lua; LazyGit executable remains optional |
| n | `<leader>hs` | Stage hunk | Git-attached buffer | `lua/randall/plugins/gitsigns.lua`:9 | Restored in config/git.lua; LazyGit executable remains optional |
| n | `<leader>hr` | Reset hunk | Git-attached buffer | `lua/randall/plugins/gitsigns.lua`:9 | Restored in config/git.lua; LazyGit executable remains optional |
| v | `<leader>hs` | Stage hunk | Git-attached buffer | `lua/randall/plugins/gitsigns.lua`:9 | Restored in config/git.lua; LazyGit executable remains optional |
| v | `<leader>hr` | Reset hunk | Git-attached buffer | `lua/randall/plugins/gitsigns.lua`:9 | Restored in config/git.lua; LazyGit executable remains optional |
| n | `<leader>hS` | Stage buffer | Git-attached buffer | `lua/randall/plugins/gitsigns.lua`:9 | Restored in config/git.lua; LazyGit executable remains optional |
| n | `<leader>hR` | Reset buffer | Git-attached buffer | `lua/randall/plugins/gitsigns.lua`:9 | Restored in config/git.lua; LazyGit executable remains optional |
| n | `<leader>hu` | Undo stage hunk | Git-attached buffer | `lua/randall/plugins/gitsigns.lua`:9 | Restored in config/git.lua; LazyGit executable remains optional |
| n | `<leader>hp` | Preview hunk | Git-attached buffer | `lua/randall/plugins/gitsigns.lua`:9 | Restored in config/git.lua; LazyGit executable remains optional |
| n | `<leader>hb` | Blame line | Git-attached buffer | `lua/randall/plugins/gitsigns.lua`:9 | Restored in config/git.lua; LazyGit executable remains optional |
| n | `<leader>hB` | Toggle line blame | Git-attached buffer | `lua/randall/plugins/gitsigns.lua`:9 | Restored in config/git.lua; LazyGit executable remains optional |
| n | `<leader>hd` | Diff this | Git-attached buffer | `lua/randall/plugins/gitsigns.lua`:9 | Restored in config/git.lua; LazyGit executable remains optional |
| n | `<leader>hD` | Diff this ~ | Git-attached buffer | `lua/randall/plugins/gitsigns.lua`:9 | Restored in config/git.lua; LazyGit executable remains optional |
| o,x | `ih` | Gitsigns select hunk | Git-attached buffer | `lua/randall/plugins/gitsigns.lua`:9 | Restored in config/git.lua; LazyGit executable remains optional |
| n | `<leader>lg` | Open lazy git | lazy key trigger | `lua/randall/plugins/lazygit.lua` | Restored in config/git.lua; LazyGit executable remains optional |
| n | `<leader>l` | Trigger linting for current file | global | `lua/randall/plugins/linting.lua`:27 | Restored through the current language lint owner; missing tools explained |
| n | `<leader>ee` | Toggle file explorer | global | `lua/randall/plugins/nvim-tree.lua`:48 | Restored in navigation stage with the same keys |
| n | `<leader>ef` | Toggle file explorer on current file | global | `lua/randall/plugins/nvim-tree.lua`:49 | Restored in navigation stage with the same keys |
| n | `<leader>ec` | Collapse file explorer | global | `lua/randall/plugins/nvim-tree.lua`:50 | Restored in navigation stage with the same keys |
| n | `<leader>er` | Refresh file explorer | global | `lua/randall/plugins/nvim-tree.lua`:51 | Restored in navigation stage with the same keys |
| n,x,o | `;` | nvim-treesitter.textobjects.repeatable_move.repeat_last_move | global | `lua/randall/plugins/nvim-treesitter-text-objects.lua`:107 | Restored with supported main APIs and native node selection; capture availability varies by language |
| n,x,o | `,` | nvim-treesitter.textobjects.repeatable_move.repeat_last_move_opposite | global | `lua/randall/plugins/nvim-treesitter-text-objects.lua`:108 | Restored with supported main APIs and native node selection; capture availability varies by language |
| n,x,o | `f` | nvim-treesitter.textobjects.repeatable_move.builtin_f | global | `lua/randall/plugins/nvim-treesitter-text-objects.lua`:111 | Restored with supported main APIs and native node selection; capture availability varies by language |
| n,x,o | `F` | nvim-treesitter.textobjects.repeatable_move.builtin_F | global | `lua/randall/plugins/nvim-treesitter-text-objects.lua`:112 | Restored with supported main APIs and native node selection; capture availability varies by language |
| n,x,o | `t` | nvim-treesitter.textobjects.repeatable_move.builtin_t | global | `lua/randall/plugins/nvim-treesitter-text-objects.lua`:113 | Restored with supported main APIs and native node selection; capture availability varies by language |
| n,x,o | `T` | nvim-treesitter.textobjects.repeatable_move.builtin_T | global | `lua/randall/plugins/nvim-treesitter-text-objects.lua`:114 | Restored with supported main APIs and native node selection; capture availability varies by language |
| n | `s` | Substitute with motion | global | `lua/randall/plugins/substitute.lua`:12 | Preserve intent; implementation pending |
| n | `ss` | Substitute line | global | `lua/randall/plugins/substitute.lua`:13 | Preserve intent; implementation pending |
| n | `S` | Substitute to end of line | global | `lua/randall/plugins/substitute.lua`:14 | Preserve intent; implementation pending |
| x | `s` | Substitute in visual mode | global | `lua/randall/plugins/substitute.lua`:15 | Preserve intent; implementation pending |
| n | `<leader>ff` | Fuzzy find files in cwd | global | `lua/randall/plugins/telescope.lua`:33 | Restored in navigation stage with the same keys |
| n | `<leader>fr` | Fuzzy find recent files | global | `lua/randall/plugins/telescope.lua`:34 | Restored in navigation stage with the same keys |
| n | `<leader>fs` | Fuzzy find string in cwd | global | `lua/randall/plugins/telescope.lua`:35 | Restored in navigation stage with the same keys |
| n | `<leader>fc` | Fuzzy find string under cursor in cwd | global | `lua/randall/plugins/telescope.lua`:36 | Restored in navigation stage with the same keys |
| n | `<leader>fh` | Fuzzy find across help tags | global | `lua/randall/plugins/telescope.lua`:42 | Restored in navigation stage with the same keys |
| n | `<leader>ft` | Find todos | global | `lua/randall/plugins/telescope.lua`:43 | Restored in navigation stage with the same keys |
| n | `<leader>fb` | Fuzzy find in buffer names | global | `lua/randall/plugins/telescope.lua`:44 | Restored in navigation stage with the same keys |
| n | `<leader>fn` | Fuzzy find in buffer names | global | `lua/randall/plugins/telescope.lua`:45 | Restored in navigation stage with the same keys |
| n | `]t` | Next todo comment | global | `lua/randall/plugins/todo-comments.lua`:11 | Restored in navigation stage with the same keys |
| n | `[t` | Previous todo comment | global | `lua/randall/plugins/todo-comments.lua`:15 | Restored in navigation stage with the same keys |
| n | `<leader>xx` | Diagnostics (Trouble) | lazy key trigger | `lua/randall/plugins/trouble.lua` | Preserve intent; implementation pending |
| n | `<leader>xX` | Buffer Diagnostics (Trouble) | lazy key trigger | `lua/randall/plugins/trouble.lua` | Preserve intent; implementation pending |
| n | `<leader>cs` | Symbols (Trouble) | lazy key trigger | `lua/randall/plugins/trouble.lua` | Preserve intent; implementation pending |
| n | `<leader>cl` | LSP Definitions / references / ... (Trouble) | lazy key trigger | `lua/randall/plugins/trouble.lua` | Preserve intent; implementation pending |
| n | `<leader>xL` | Location List (Trouble) | lazy key trigger | `lua/randall/plugins/trouble.lua` | Preserve intent; implementation pending |
| n | `<leader>xQ` | Quickfix List (Trouble) | lazy key trigger | `lua/randall/plugins/trouble.lua` | Preserve intent; implementation pending |
| n | `<leader>gd` | Git diff vertical split | global | `lua/randall/plugins/vim-fugitive.lua`:6 | Restored in config/git.lua; LazyGit executable remains optional |
| n | `gdh` | Git merge accept head this chunk | global | `lua/randall/plugins/vim-fugitive.lua`:7 | Restored in config/git.lua; LazyGit executable remains optional |
| n | `gdl` | Git merge accept leaf this chunk | global | `lua/randall/plugins/vim-fugitive.lua`:8 | Restored in config/git.lua; LazyGit executable remains optional |
| n | `<leader>gr` | Git continue rebasing | global | `lua/randall/plugins/vim-fugitive.lua`:9 | Restored in config/git.lua; LazyGit executable remains optional |
| n | `<leader>gw` | Git write | global | `lua/randall/plugins/vim-fugitive.lua`:10 | Restored in config/git.lua; LazyGit executable remains optional |
| n | `<leader>gs` | Git status | global | `lua/randall/plugins/vim-fugitive.lua`:11 | Restored in config/git.lua; LazyGit executable remains optional |
| n | `<leader>sm` | Maximize/minimize a split | lazy key trigger | `lua/randall/plugins/vim-maximizer.lua` | Preserve intent; implementation pending |
| n | `gR` | Show LSP references | LSP-attached buffer | `lua/randall/lsp.lua`:11 | Restored with native LSP APIs; picker and diagnostic keys retained from earlier stages |
| n | `gD` | Go to declaration | LSP-attached buffer | `lua/randall/lsp.lua`:14 | Restored with native LSP APIs; picker and diagnostic keys retained from earlier stages |
| n | `gd` | Show LSP definition | LSP-attached buffer | `lua/randall/lsp.lua`:17 | Restored with native LSP APIs; picker and diagnostic keys retained from earlier stages |
| n | `gi` | Show LSP implementations | LSP-attached buffer | `lua/randall/lsp.lua`:20 | Restored with native LSP APIs; picker and diagnostic keys retained from earlier stages |
| n | `gt` | Show LSP type definitions | LSP-attached buffer | `lua/randall/lsp.lua`:23 | Restored with native LSP APIs; picker and diagnostic keys retained from earlier stages |
| n,v | `<leader>ca` | See available code actions | LSP-attached buffer | `lua/randall/lsp.lua`:26 | Restored with native LSP APIs; picker and diagnostic keys retained from earlier stages |
| n | `<leader>rn` | Smart rename | LSP-attached buffer | `lua/randall/lsp.lua`:29 | Restored with native LSP APIs; picker and diagnostic keys retained from earlier stages |
| n | `<leader>D` | Show buffer diagnostics | LSP-attached buffer | `lua/randall/lsp.lua`:32 | Restored with native LSP APIs; picker and diagnostic keys retained from earlier stages |
| n | `<leader>d` | Show line diagnostics | LSP-attached buffer | `lua/randall/lsp.lua`:35 | Restored with native LSP APIs; picker and diagnostic keys retained from earlier stages |
| n | `[d` | Go to previous diagnostic | LSP-attached buffer | `lua/randall/lsp.lua`:38 | Restored with native LSP APIs; picker and diagnostic keys retained from earlier stages |
| n | `]d` | Go to next diagnostic | LSP-attached buffer | `lua/randall/lsp.lua`:43 | Restored with native LSP APIs; picker and diagnostic keys retained from earlier stages |
| n | `K` | Show documentation for what is under cursor | LSP-attached buffer | `lua/randall/lsp.lua`:48 | Restored with native LSP APIs; picker and diagnostic keys retained from earlier stages |
| n | `<leader>rs` | Restart LSP | LSP-attached buffer | `lua/randall/lsp.lua`:51 | Restored with native LSP APIs; picker and diagnostic keys retained from earlier stages |
| n | `<C-]>` | nvim-tree: CD | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:60 | Preserve intent; implementation pending |
| n | `<C-e>` | nvim-tree: Open: In Place | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:61 | Preserve intent; implementation pending |
| n | `<C-k>` | nvim-tree: Info | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:62 | Preserve intent; implementation pending |
| n | `<C-r>` | nvim-tree: Rename: Omit Filename | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:63 | Preserve intent; implementation pending |
| n | `<C-t>` | nvim-tree: Open: New Tab | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:64 | Preserve intent; implementation pending |
| n | `<C-v>` | nvim-tree: Open: Vertical Split | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:65 | Preserve intent; implementation pending |
| n | `<C-x>` | nvim-tree: Open: Horizontal Split | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:66 | Preserve intent; implementation pending |
| n | `<BS>` | nvim-tree: Close Directory | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:67 | Preserve intent; implementation pending |
| n | `<CR>` | nvim-tree: Open | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:68 | Preserve intent; implementation pending |
| n,x | `<Del>` | nvim-tree: Delete | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:69 | Preserve intent; implementation pending |
| n | `<Tab>` | nvim-tree: Open Preview | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:70 | Preserve intent; implementation pending |
| n | `>` | nvim-tree: Next Sibling | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:71 | Preserve intent; implementation pending |
| n | `<` | nvim-tree: Previous Sibling | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:72 | Preserve intent; implementation pending |
| n | `.` | nvim-tree: Run Command | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:73 | Preserve intent; implementation pending |
| n | `-` | nvim-tree: Up | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:74 | Preserve intent; implementation pending |
| n | `a` | nvim-tree: Create File Or Directory | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:75 | Preserve intent; implementation pending |
| n | `bd` | nvim-tree: Delete Bookmarked | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:76 | Preserve intent; implementation pending |
| n | `bt` | nvim-tree: Trash Bookmarked | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:77 | Preserve intent; implementation pending |
| n | `bmv` | nvim-tree: Move Bookmarked | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:78 | Preserve intent; implementation pending |
| n | `B` | nvim-tree: Toggle Filter: No Buffer | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:79 | Preserve intent; implementation pending |
| n,x | `c` | nvim-tree: Copy | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:80 | Preserve intent; implementation pending |
| n | `C` | nvim-tree: Toggle Filter: Git Clean | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:81 | Preserve intent; implementation pending |
| n | `[c` | nvim-tree: Prev Git | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:82 | Preserve intent; implementation pending |
| n | `]c` | nvim-tree: Next Git | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:83 | Preserve intent; implementation pending |
| n,x | `d` | nvim-tree: Delete | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:84 | Preserve intent; implementation pending |
| n,x | `D` | nvim-tree: Trash | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:85 | Preserve intent; implementation pending |
| n | `E` | nvim-tree: Expand All | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:86 | Preserve intent; implementation pending |
| n | `e` | nvim-tree: Rename: Basename | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:87 | Preserve intent; implementation pending |
| n | `]e` | nvim-tree: Next Diagnostic | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:88 | Preserve intent; implementation pending |
| n | `[e` | nvim-tree: Prev Diagnostic | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:89 | Preserve intent; implementation pending |
| n | `F` | nvim-tree: Live Filter: Clear | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:90 | Preserve intent; implementation pending |
| n | `f` | nvim-tree: Live Filter: Start | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:91 | Preserve intent; implementation pending |
| n | `g?` | nvim-tree: Help | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:92 | Preserve intent; implementation pending |
| n,x | `gy` | nvim-tree: Copy Absolute Path | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:93 | Preserve intent; implementation pending |
| n | `ge` | nvim-tree: Copy Basename | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:94 | Preserve intent; implementation pending |
| n | `H` | nvim-tree: Toggle Filter: Dotfiles | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:95 | Preserve intent; implementation pending |
| n | `I` | nvim-tree: Toggle Filter: Git Ignored | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:96 | Preserve intent; implementation pending |
| n | `J` | nvim-tree: Last Sibling | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:97 | Preserve intent; implementation pending |
| n | `K` | nvim-tree: First Sibling | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:98 | Preserve intent; implementation pending |
| n | `L` | nvim-tree: Toggle Group Empty | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:99 | Preserve intent; implementation pending |
| n | `M` | nvim-tree: Toggle Filter: No Bookmark | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:100 | Preserve intent; implementation pending |
| n,x | `m` | nvim-tree: Toggle Bookmark | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:101 | Preserve intent; implementation pending |
| n | `o` | nvim-tree: Open | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:102 | Preserve intent; implementation pending |
| n | `O` | nvim-tree: Open: No Window Picker | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:103 | Preserve intent; implementation pending |
| n | `p` | nvim-tree: Paste | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:104 | Preserve intent; implementation pending |
| n | `gp` | nvim-tree: Move | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:105 | Preserve intent; implementation pending |
| n | `P` | nvim-tree: Parent Directory | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:106 | Preserve intent; implementation pending |
| n | `q` | nvim-tree: Close | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:107 | Preserve intent; implementation pending |
| n | `r` | nvim-tree: Rename | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:108 | Preserve intent; implementation pending |
| n | `R` | nvim-tree: Refresh | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:109 | Preserve intent; implementation pending |
| n | `s` | nvim-tree: Run System | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:110 | Preserve intent; implementation pending |
| n | `S` | nvim-tree: Search | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:111 | Preserve intent; implementation pending |
| n | `u` | nvim-tree: Rename: Full Path | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:112 | Preserve intent; implementation pending |
| n | `U` | nvim-tree: Toggle Filter: Custom | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:113 | Preserve intent; implementation pending |
| n | `W` | nvim-tree: Collapse All | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:114 | Preserve intent; implementation pending |
| n,x | `x` | nvim-tree: Cut | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:115 | Preserve intent; implementation pending |
| n | `y` | nvim-tree: Copy Name | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:116 | Preserve intent; implementation pending |
| n | `Y` | nvim-tree: Copy Relative Path | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:117 | Preserve intent; implementation pending |
| n | `<2-LeftMouse>` | nvim-tree: Open | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:118 | Preserve intent; implementation pending |
| n | `<2-RightMouse>` | nvim-tree: CD | plugin default (local context) | `nvim-tree.lua/lua/nvim-tree/keymap.lua`:119 | Preserve intent; implementation pending |
| i | `<C-g>s` | Add a surrounding pair around the cursor (insert mode) | plugin default (local context) | `nvim-surround/plugin/nvim-surround.lua`:30 | Preserve intent; implementation pending |
| i | `<C-g>S` | Add a surrounding pair around the cursor, on new lines (insert mode) | plugin default (local context) | `nvim-surround/plugin/nvim-surround.lua`:33 | Preserve intent; implementation pending |
| n | `ys` | Add a surrounding pair around a motion (normal mode) | plugin default (local context) | `nvim-surround/plugin/nvim-surround.lua`:38 | Preserve intent; implementation pending |
| n | `yss` | Add a surrounding pair around the current line (normal mode) | plugin default (local context) | `nvim-surround/plugin/nvim-surround.lua`:41 | Preserve intent; implementation pending |
| n | `yS` | Add a surrounding pair around a motion, on new lines (normal mode) | plugin default (local context) | `nvim-surround/plugin/nvim-surround.lua`:44 | Preserve intent; implementation pending |
| n | `ySS` | Add a surrounding pair around the current line, on new lines (normal mode) | plugin default (local context) | `nvim-surround/plugin/nvim-surround.lua`:47 | Preserve intent; implementation pending |
| n | `ds` | Delete a surrounding pair | plugin default (local context) | `nvim-surround/plugin/nvim-surround.lua`:50 | Preserve intent; implementation pending |
| n | `cs` | Change a surrounding pair | plugin default (local context) | `nvim-surround/plugin/nvim-surround.lua`:53 | Preserve intent; implementation pending |
| n | `cS` | Change a surrounding pair, putting replacements on new lines | plugin default (local context) | `nvim-surround/plugin/nvim-surround.lua`:56 | Preserve intent; implementation pending |
| x | `S` | Add a surrounding pair around a visual selection | plugin default (local context) | `nvim-surround/plugin/nvim-surround.lua`:61 | Preserve intent; implementation pending |
| x | `gS` | Add a surrounding pair around a visual selection, on new lines | plugin default (local context) | `nvim-surround/plugin/nvim-surround.lua`:64 | Preserve intent; implementation pending |
| i | `<C-Space>` | <cmp.mapping.complete()> | completion insert menu | `lua/randall/plugins/nvim-cmp.lua` | Restored in config/completion.lua; added local snippet Tab/Shift-Tab jumps and source metrics |
| i | `<C-b>` | <cmp.mapping.scroll_docs()> | completion insert menu | `lua/randall/plugins/nvim-cmp.lua` | Restored in config/completion.lua; added local snippet Tab/Shift-Tab jumps and source metrics |
| i | `<C-e>` | <cmp.mapping.abort()> | completion insert menu | `lua/randall/plugins/nvim-cmp.lua` | Restored in config/completion.lua; added local snippet Tab/Shift-Tab jumps and source metrics |
| i | `<C-f>` | <cmp.mapping.scroll_docs()> | completion insert menu | `lua/randall/plugins/nvim-cmp.lua` | Restored in config/completion.lua; added local snippet Tab/Shift-Tab jumps and source metrics |
| i | `<C-j>` | <cmp.mapping.select_next_item()> | completion insert menu | `lua/randall/plugins/nvim-cmp.lua` | Restored in config/completion.lua; added local snippet Tab/Shift-Tab jumps and source metrics |
| i | `<C-k>` | <cmp.mapping.select_prev_item()> | completion insert menu | `lua/randall/plugins/nvim-cmp.lua` | Restored in config/completion.lua; added local snippet Tab/Shift-Tab jumps and source metrics |
| i | `<CR>` | <cmp.mapping.confirm()> | completion insert menu | `lua/randall/plugins/nvim-cmp.lua` | Restored in config/completion.lua; added local snippet Tab/Shift-Tab jumps and source metrics |
| n,x,o | `]C` | Next class end | Tree-sitter move/goto_next_end (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| n,x,o | `]F` | Next function call end | Tree-sitter move/goto_next_end (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| n,x,o | `]I` | Next conditional end | Tree-sitter move/goto_next_end (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| n,x,o | `]L` | Next loop end | Tree-sitter move/goto_next_end (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| n,x,o | `]M` | Next method/function def end | Tree-sitter move/goto_next_end (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| n,x,o | `]c` | Next class start | Tree-sitter move/goto_next_start (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| n,x,o | `]f` | Next function call start | Tree-sitter move/goto_next_start (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| n,x,o | `]i` | Next conditional start | Tree-sitter move/goto_next_start (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| n,x,o | `]l` | Next loop start | Tree-sitter move/goto_next_start (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| n,x,o | `]m` | Next method/function def start | Tree-sitter move/goto_next_start (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| n,x,o | `]s` | Next scope | Tree-sitter move/goto_next_start (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| n,x,o | `]z` | Next fold | Tree-sitter move/goto_next_start (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| n,x,o | `[C` | Prev class end | Tree-sitter move/goto_previous_end (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| n,x,o | `[F` | Prev function call end | Tree-sitter move/goto_previous_end (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| n,x,o | `[I` | Prev conditional end | Tree-sitter move/goto_previous_end (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| n,x,o | `[L` | Prev loop end | Tree-sitter move/goto_previous_end (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| n,x,o | `[M` | Prev method/function def end | Tree-sitter move/goto_previous_end (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| n,x,o | `[c` | Prev class start | Tree-sitter move/goto_previous_start (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| n,x,o | `[f` | Prev function call start | Tree-sitter move/goto_previous_start (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| n,x,o | `[i` | Prev conditional start | Tree-sitter move/goto_previous_start (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| n,x,o | `[l` | Prev loop start | Tree-sitter move/goto_previous_start (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| n,x,o | `[m` | Prev method/function def start | Tree-sitter move/goto_previous_start (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| x,o | `a:` | Select outer part of an object property | Tree-sitter select/keymaps (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| x,o | `a=` | Select outer part of an assignment | Tree-sitter select/keymaps (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| x,o | `aa` | Select outer part of a parameter/argument | Tree-sitter select/keymaps (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| x,o | `ac` | Select outer part of a class | Tree-sitter select/keymaps (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| x,o | `af` | Select outer part of a function call | Tree-sitter select/keymaps (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| x,o | `ai` | Select outer part of a conditional | Tree-sitter select/keymaps (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| x,o | `al` | Select outer part of a loop | Tree-sitter select/keymaps (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| x,o | `am` | Select outer part of a method/function definition | Tree-sitter select/keymaps (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| x,o | `i:` | Select inner part of an object property | Tree-sitter select/keymaps (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| x,o | `i=` | Select inner part of an assignment | Tree-sitter select/keymaps (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| x,o | `ia` | Select inner part of a parameter/argument | Tree-sitter select/keymaps (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| x,o | `ic` | Select inner part of a class | Tree-sitter select/keymaps (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| x,o | `if` | Select inner part of a function call | Tree-sitter select/keymaps (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| x,o | `ii` | Select inner part of a conditional | Tree-sitter select/keymaps (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| x,o | `il` | Select inner part of a loop | Tree-sitter select/keymaps (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| x,o | `im` | Select inner part of a method/function definition | Tree-sitter select/keymaps (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| x,o | `l:` | Select left part of an object property | Tree-sitter select/keymaps (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| x,o | `l=` | Select left hand side of an assignment | Tree-sitter select/keymaps (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| x,o | `r:` | Select right part of an object property | Tree-sitter select/keymaps (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| x,o | `r=` | Select right hand side of an assignment | Tree-sitter select/keymaps (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| n | `<leader>n:` | @property.outer | Tree-sitter swap/swap_next (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| n | `<leader>na` | @parameter.inner | Tree-sitter swap/swap_next (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| n | `<leader>nm` | @function.outer | Tree-sitter swap/swap_next (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| n | `<leader>p:` | @property.outer | Tree-sitter swap/swap_previous (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| n | `<leader>pa` | @parameter.inner | Tree-sitter swap/swap_previous (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| n | `<leader>pm` | @function.outer | Tree-sitter swap/swap_previous (declared; broken setup) | `lua/randall/plugins/nvim-treesitter-text-objects.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| i | `<C-j>` | <telescope.actions.move_selection_next> | Telescope picker override | `lua/randall/plugins/telescope.lua` | Restored in navigation stage with the same keys |
| i | `<C-k>` | <telescope.actions.move_selection_previous> | Telescope picker override | `lua/randall/plugins/telescope.lua` | Restored in navigation stage with the same keys |
| i | `<C-q>` | <telescope.actions.send_selected_to_qflist+action> | Telescope picker override | `lua/randall/plugins/telescope.lua` | Restored in navigation stage with the same keys |
| n | `<C-space>` | init_selection | Tree-sitter incremental selection | `lua/randall/plugins/treesitter.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| x | `<bs>` | node_decremental | Tree-sitter incremental selection | `lua/randall/plugins/treesitter.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| x | `<C-space>` | node_incremental | Tree-sitter incremental selection | `lua/randall/plugins/treesitter.lua` | Restored with supported main APIs and native node selection; capture availability varies by language |
| n | `gbc` | block | Comment default/toggler | `Comment.nvim/lua/Comment/config.lua` | Preserve intent; implementation pending |
| n | `gcc` | line | Comment default/toggler | `Comment.nvim/lua/Comment/config.lua` | Preserve intent; implementation pending |
| n,x | `gb` | block | Comment default/opleader | `Comment.nvim/lua/Comment/config.lua` | Preserve intent; implementation pending |
| n,x | `gc` | line | Comment default/opleader | `Comment.nvim/lua/Comment/config.lua` | Preserve intent; implementation pending |
| n | `gcO` | above | Comment default/extra | `Comment.nvim/lua/Comment/config.lua` | Preserve intent; implementation pending |
| n | `gco` | below | Comment default/extra | `Comment.nvim/lua/Comment/config.lua` | Preserve intent; implementation pending |
| n | `gcA` | eol | Comment default/extra | `Comment.nvim/lua/Comment/config.lua` | Preserve intent; implementation pending |
| i | `<C-c>` | Close | Dressing input default | `dressing.nvim/lua/dressing/config.lua` | Compare replacement UI keys before removing Dressing |
| i | `<CR>` | Confirm | Dressing input default | `dressing.nvim/lua/dressing/config.lua` | Compare replacement UI keys before removing Dressing |
| i | `<Down>` | HistoryNext | Dressing input default | `dressing.nvim/lua/dressing/config.lua` | Compare replacement UI keys before removing Dressing |
| i | `<Up>` | HistoryPrev | Dressing input default | `dressing.nvim/lua/dressing/config.lua` | Compare replacement UI keys before removing Dressing |
| n | `<CR>` | Confirm | Dressing input default | `dressing.nvim/lua/dressing/config.lua` | Compare replacement UI keys before removing Dressing |
| n | `<Esc>` | Close | Dressing input default | `dressing.nvim/lua/dressing/config.lua` | Compare replacement UI keys before removing Dressing |
| n | `<C-c>` | Close | Dressing builtin select backend | `dressing.nvim/lua/dressing/config.lua` | Compare replacement UI keys before removing Dressing |
| n | `<CR>` | Confirm | Dressing builtin select backend | `dressing.nvim/lua/dressing/config.lua` | Compare replacement UI keys before removing Dressing |
| n | `<Esc>` | Close | Dressing builtin select backend | `dressing.nvim/lua/dressing/config.lua` | Compare replacement UI keys before removing Dressing |
| i | `<2-LeftMouse>` | {"1": "<telescope.actions.double_mouse_click>", "opts": {"expr": true}, "type": "action"} | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| i | `<C-/>` | <telescope.actions.which_key> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| i | `<C-_>` | <telescope.actions.which_key> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| i | `<C-c>` | <telescope.actions.close> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| i | `<C-d>` | <telescope.actions.preview_scrolling_down> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| i | `<C-f>` | <telescope.actions.preview_scrolling_left> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| i | `<C-j>` | <telescope.actions.nop> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| i | `<C-k>` | <telescope.actions.preview_scrolling_right> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| i | `<C-l>` | <telescope.actions.complete_tag> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| i | `<C-n>` | <telescope.actions.move_selection_next> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| i | `<C-p>` | <telescope.actions.move_selection_previous> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| i | `<C-q>` | <telescope.actions.send_to_qflist+action> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| i | `<C-r><C-a>` | <telescope.actions.insert_original_cWORD> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| i | `<C-r><C-f>` | <telescope.actions.insert_original_cfile> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| i | `<C-r><C-l>` | <telescope.actions.insert_original_cline> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| i | `<C-r><C-w>` | <telescope.actions.insert_original_cword> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| i | `<C-t>` | <telescope.actions.select_tab> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| i | `<C-u>` | <telescope.actions.preview_scrolling_up> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| i | `<C-v>` | <telescope.actions.select_vertical> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| i | `<C-w>` | {"1": "<c-s-w>", "type": "command"} | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| i | `<C-x>` | <telescope.actions.select_horizontal> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| i | `<CR>` | <telescope.actions.select_default> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| i | `<Down>` | <telescope.actions.move_selection_next> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| i | `<LeftMouse>` | {"1": "<telescope.actions.mouse_click>", "opts": {"expr": true}, "type": "action"} | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| i | `<M-f>` | <telescope.actions.results_scrolling_left> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| i | `<M-k>` | <telescope.actions.results_scrolling_right> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| i | `<M-q>` | <telescope.actions.send_selected_to_qflist+action> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| i | `<PageDown>` | <telescope.actions.results_scrolling_down> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| i | `<PageUp>` | <telescope.actions.results_scrolling_up> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| i | `<S-Tab>` | <telescope.actions.toggle_selection+action> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| i | `<Tab>` | <telescope.actions.toggle_selection+action> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| i | `<Up>` | <telescope.actions.move_selection_previous> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| n | `<2-LeftMouse>` | {"1": "<telescope.actions.double_mouse_click>", "opts": {"expr": true}, "type": "action"} | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| n | `<C-d>` | <telescope.actions.preview_scrolling_down> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| n | `<C-f>` | <telescope.actions.preview_scrolling_left> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| n | `<C-k>` | <telescope.actions.preview_scrolling_right> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| n | `<C-q>` | <telescope.actions.send_to_qflist+action> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| n | `<C-t>` | <telescope.actions.select_tab> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| n | `<C-u>` | <telescope.actions.preview_scrolling_up> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| n | `<C-v>` | <telescope.actions.select_vertical> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| n | `<C-x>` | <telescope.actions.select_horizontal> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| n | `<CR>` | <telescope.actions.select_default> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| n | `<Down>` | <telescope.actions.move_selection_next> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| n | `<LeftMouse>` | {"1": "<telescope.actions.mouse_click>", "opts": {"expr": true}, "type": "action"} | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| n | `<M-f>` | <telescope.actions.results_scrolling_left> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| n | `<M-k>` | <telescope.actions.results_scrolling_right> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| n | `<M-q>` | <telescope.actions.send_selected_to_qflist+action> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| n | `<PageDown>` | <telescope.actions.results_scrolling_down> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| n | `<PageUp>` | <telescope.actions.results_scrolling_up> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| n | `<S-Tab>` | <telescope.actions.toggle_selection+action> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| n | `<Tab>` | <telescope.actions.toggle_selection+action> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| n | `<Up>` | <telescope.actions.move_selection_previous> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| n | `<esc>` | <telescope.actions.close> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| n | `?` | <telescope.actions.which_key> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| n | `G` | <telescope.actions.move_to_bottom> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| n | `H` | <telescope.actions.move_to_top> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| n | `L` | <telescope.actions.move_to_bottom> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| n | `M` | <telescope.actions.move_to_middle> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| n | `gg` | <telescope.actions.move_to_top> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| n | `j` | <telescope.actions.move_selection_next> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| n | `k` | <telescope.actions.move_selection_previous> | Telescope picker default (overrides take precedence) | `telescope.nvim/lua/telescope/mappings.lua` | Preserve intent; implementation pending |
| n | `<2-leftmouse>` | jump | Trouble view default | `trouble.nvim/lua/trouble/config/init.lua` | Preserve intent; implementation pending |
| n | `<c-s>` | jump_split | Trouble view default | `trouble.nvim/lua/trouble/config/init.lua` | Preserve intent; implementation pending |
| n | `<c-v>` | jump_vsplit | Trouble view default | `trouble.nvim/lua/trouble/config/init.lua` | Preserve intent; implementation pending |
| n | `<cr>` | jump | Trouble view default | `trouble.nvim/lua/trouble/config/init.lua` | Preserve intent; implementation pending |
| n | `<esc>` | cancel | Trouble view default | `trouble.nvim/lua/trouble/config/init.lua` | Preserve intent; implementation pending |
| n | `?` | help | Trouble view default | `trouble.nvim/lua/trouble/config/init.lua` | Preserve intent; implementation pending |
| n | `P` | toggle_preview | Trouble view default | `trouble.nvim/lua/trouble/config/init.lua` | Preserve intent; implementation pending |
| n | `R` | toggle_refresh | Trouble view default | `trouble.nvim/lua/trouble/config/init.lua` | Preserve intent; implementation pending |
| n | `[[` | prev | Trouble view default | `trouble.nvim/lua/trouble/config/init.lua` | Preserve intent; implementation pending |
| n | `]]` | next | Trouble view default | `trouble.nvim/lua/trouble/config/init.lua` | Preserve intent; implementation pending |
| v | `d` | delete | Trouble view default | `trouble.nvim/lua/trouble/config/init.lua` | Preserve intent; implementation pending |
| n | `dd` | delete | Trouble view default | `trouble.nvim/lua/trouble/config/init.lua` | Preserve intent; implementation pending |
| n | `gb` | Toggle Current Buffer Filter | Trouble view default | `trouble.nvim/lua/trouble/config/init.lua` | Preserve intent; implementation pending |
| n | `i` | inspect | Trouble view default | `trouble.nvim/lua/trouble/config/init.lua` | Preserve intent; implementation pending |
| n | `o` | jump_close | Trouble view default | `trouble.nvim/lua/trouble/config/init.lua` | Preserve intent; implementation pending |
| n | `p` | preview | Trouble view default | `trouble.nvim/lua/trouble/config/init.lua` | Preserve intent; implementation pending |
| n | `q` | close | Trouble view default | `trouble.nvim/lua/trouble/config/init.lua` | Preserve intent; implementation pending |
| n | `r` | refresh | Trouble view default | `trouble.nvim/lua/trouble/config/init.lua` | Preserve intent; implementation pending |
| n | `s` | Toggle Severity Filter | Trouble view default | `trouble.nvim/lua/trouble/config/init.lua` | Preserve intent; implementation pending |
| n | `zA` | fold_toggle_recursive | Trouble view default | `trouble.nvim/lua/trouble/config/init.lua` | Preserve intent; implementation pending |
| n | `zC` | fold_close_recursive | Trouble view default | `trouble.nvim/lua/trouble/config/init.lua` | Preserve intent; implementation pending |
| n | `zM` | fold_close_all | Trouble view default | `trouble.nvim/lua/trouble/config/init.lua` | Preserve intent; implementation pending |
| n | `zN` | fold_enable | Trouble view default | `trouble.nvim/lua/trouble/config/init.lua` | Preserve intent; implementation pending |
| n | `zO` | fold_open_recursive | Trouble view default | `trouble.nvim/lua/trouble/config/init.lua` | Preserve intent; implementation pending |
| n | `zR` | fold_open_all | Trouble view default | `trouble.nvim/lua/trouble/config/init.lua` | Preserve intent; implementation pending |
| n | `zX` | fold_update_all | Trouble view default | `trouble.nvim/lua/trouble/config/init.lua` | Preserve intent; implementation pending |
| n | `za` | fold_toggle | Trouble view default | `trouble.nvim/lua/trouble/config/init.lua` | Preserve intent; implementation pending |
| n | `zc` | fold_close | Trouble view default | `trouble.nvim/lua/trouble/config/init.lua` | Preserve intent; implementation pending |
| n | `zi` | fold_toggle_enable | Trouble view default | `trouble.nvim/lua/trouble/config/init.lua` | Preserve intent; implementation pending |
| n | `zm` | fold_more | Trouble view default | `trouble.nvim/lua/trouble/config/init.lua` | Preserve intent; implementation pending |
| n | `zn` | fold_disable | Trouble view default | `trouble.nvim/lua/trouble/config/init.lua` | Preserve intent; implementation pending |
| n | `zo` | fold_open | Trouble view default | `trouble.nvim/lua/trouble/config/init.lua` | Preserve intent; implementation pending |
| n | `zr` | fold_reduce | Trouble view default | `trouble.nvim/lua/trouble/config/init.lua` | Preserve intent; implementation pending |
| n | `zx` | fold_update | Trouble view default | `trouble.nvim/lua/trouble/config/init.lua` | Preserve intent; implementation pending |
| n | `{` | prev | Trouble view default | `trouble.nvim/lua/trouble/config/init.lua` | Preserve intent; implementation pending |
| n | `}` | next | Trouble view default | `trouble.nvim/lua/trouble/config/init.lua` | Preserve intent; implementation pending |
| n | `<C-h>` | TmuxNavigate left | default; terminal h/j/k/l only under tmux/FZF guard | `vim-tmux-navigator/plugin/tmux_navigator.vim` | Restored through startup-loaded vim-tmux-navigator |
| n | `<C-j>` | TmuxNavigate down | default; terminal h/j/k/l only under tmux/FZF guard | `vim-tmux-navigator/plugin/tmux_navigator.vim` | Restored through startup-loaded vim-tmux-navigator |
| n | `<C-k>` | TmuxNavigate up | default; terminal h/j/k/l only under tmux/FZF guard | `vim-tmux-navigator/plugin/tmux_navigator.vim` | Restored through startup-loaded vim-tmux-navigator |
| n | `<C-l>` | TmuxNavigate right | default; terminal h/j/k/l only under tmux/FZF guard | `vim-tmux-navigator/plugin/tmux_navigator.vim` | Restored through startup-loaded vim-tmux-navigator |
| n | `<C-\>` | TmuxNavigate previous | default; terminal h/j/k/l only under tmux/FZF guard | `vim-tmux-navigator/plugin/tmux_navigator.vim` | Restored through startup-loaded vim-tmux-navigator |
| i | `<Down>` | next item, Select behavior | cmp insert preset (overrides take precedence) | `nvim-cmp/lua/cmp/config/mapping.lua` | Restored in config/completion.lua; added local snippet Tab/Shift-Tab jumps and source metrics |
| i | `<Up>` | previous item, Select behavior | cmp insert preset (overrides take precedence) | `nvim-cmp/lua/cmp/config/mapping.lua` | Restored in config/completion.lua; added local snippet Tab/Shift-Tab jumps and source metrics |
| i | `<C-n>` | next item or trigger completion | cmp insert preset (overrides take precedence) | `nvim-cmp/lua/cmp/config/mapping.lua` | Restored in config/completion.lua; added local snippet Tab/Shift-Tab jumps and source metrics |
| i | `<C-p>` | previous item or trigger completion | cmp insert preset (overrides take precedence) | `nvim-cmp/lua/cmp/config/mapping.lua` | Restored in config/completion.lua; added local snippet Tab/Shift-Tab jumps and source metrics |
| i | `<C-y>` | confirm select=false | cmp insert preset (overrides take precedence) | `nvim-cmp/lua/cmp/config/mapping.lua` | Restored in config/completion.lua; added local snippet Tab/Shift-Tab jumps and source metrics |
| i | `<C-e>` | abort override | cmp insert preset (overrides take precedence) | `nvim-cmp/lua/cmp/config/mapping.lua` | Restored in config/completion.lua; added local snippet Tab/Shift-Tab jumps and source metrics |
| i | `<CR>` | paired newline (completion also maps CR) | autopairs insert defaults | `nvim-autopairs/lua/nvim-autopairs.lua` | Preserve intent; implementation pending |
| i | `<BS>` | paired backspace | autopairs insert defaults | `nvim-autopairs/lua/nvim-autopairs.lua` | Preserve intent; implementation pending |
| n | `e` | new file | Alpha dashboard button | `lua/randall/plugins/alpha.lua` | Preserve intent; implementation pending |
| n | `<leader>ee` | explorer | Alpha dashboard button | `lua/randall/plugins/alpha.lua` | Preserve intent; implementation pending |
| n | `<leader>ff` | find file | Alpha dashboard button | `lua/randall/plugins/alpha.lua` | Preserve intent; implementation pending |
| n | `<leader>fs` | find word | Alpha dashboard button | `lua/randall/plugins/alpha.lua` | Preserve intent; implementation pending |
| n | `<leader>wr` | restore session | Alpha dashboard button | `lua/randall/plugins/alpha.lua` | Preserve intent; implementation pending |
| n | `q` | quit | Alpha dashboard button | `lua/randall/plugins/alpha.lua` | Preserve intent; implementation pending |
| n | `<C-d>` | scroll down | Which-key popup | `which-key.nvim/lua/which-key/config.lua` | Preserve intent; implementation pending |
| n | `<C-u>` | scroll up | Which-key popup | `which-key.nvim/lua/which-key/config.lua` | Preserve intent; implementation pending |
| n | `q` | close task editor | Doing editor | `doing.nvim/lua/doing.lua:142` | Preserve intent; implementation pending |

Core Neovim's entire default keyspace is not repeated here. This table covers explicit live declarations and user-facing defaults in the configured editor/plugin interfaces. Dynamically contributed LSP server actions, snippet-defined keys and external LazyGit/tmux application bindings depend on runtime or external configuration and are not asserted as verified.
