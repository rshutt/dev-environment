# Plugin audit

Reviewed 14 December 2026 against all live Lua files, 46 locked checkouts, installed Neovim 0.13 help, upstream repository metadata and selected upstream migration notices. The disposition table records audit proposals and subsequently confirmed manager/formatting choices. Usage is unknown for every plugin. The [foundation](foundation.md) and [navigation/Git stage](navigation-git.md) now implement core editing, the explorer, pickers and Git workflows. [Completion/snippets and local source counts](completion.md) are also implemented. [Supported syntax and textobjects](syntax.md) are also implemented; the first [language/formatting stage](languages.md) implements Terraform, YAML/Helm, Bash and Ansible. Other language modules remain upcoming.

All 46 checkout HEADs matched the lockfile. A matching lock does not establish support for Neovim 0.13, clean worktrees, available external tools or matching parser binaries. The original source-path namespace appears only as evidence; new modules will use neutral names.

The earlier automatically selected README descriptions have been replaced by reviewed purposes and dependency edges. Source declarations were evaluated with inert module proxies, so configuration functions could be inspected without loading the live profile or provisioning tools. This captures intent, not proof that every declared binding is effective. [Structured source evidence](source-evidence.json), [full pins](plugin-inventory.json), [maintenance metadata](upstream-maintenance.json), [keymap table](keybinding-audit.md), [tool audit](external-tools.md), and [manager experiments](plugin-manager-comparison.md) provide the evidence trail.

## Proposed disposition of all 46 plugins

Replacement costs are qualitative migration effort, not a judgment of plugin quality. A small plugin may preserve a valuable workflow; fewer plugins is not the objective.

| Plugin | Purpose | Native option | Proposed action | Replacement cost |
|---|---|---|---|---|
| [Comment.nvim](#commentnvim) | Comment operators, block comments and embedded-language hook | Native gc/gcc; block and extra commands need parity checks | Trial native commenting; retain until block/embedded tests pass | Medium: gb/gbc/gco/gcO/gcA and mixed languages |
| [LuaSnip](#luasnip) | Snippet engine used by cmp | vim.snippet | Retain with cmp; reassess after completion trial | Medium: snippet compatibility and expansion/jump behavior |
| [alpha-nvim](#alpha-nvim) | Startup dashboard with familiar launch shortcuts | Empty buffer plus commands | Keep initially; optional by preference | Low: recreate six launch actions |
| [auto-session](#auto-session) | Save/restore sessions per working directory | mksession/source | Keep initially with candidate-only storage | Medium: exclusions, trust, cwd and restore lifecycle |
| [bufferline.nvim](#bufferlinenvim) | Tab-page display, configured in tabs mode | tabline / showtabline | Trial native tabline; preserve tab workflow | Low–medium: visual parity, fix deprecated helper if retained |
| [cmp-buffer](#cmp-buffer) | Completion from buffer words | Built-in keyword completion | Keep with cmp; fold into alternative if chosen | Low in isolation; coupled to engine decision |
| [cmp-nvim-lsp](#cmp-nvim-lsp) | Completion capability adapter and LSP source | vim.lsp.completion | Keep with cmp; explicitly configure capabilities | Medium: verify client capabilities, snippet support |
| [cmp-path](#cmp-path) | Filesystem path completion source | Built-in file completion | Keep with cmp | Low; preserve mixed-source menu behavior |
| [cmp_luasnip](#cmpluasnip) | Bridge LuaSnip to cmp menu | vim.snippet plus native completion glue | Keep only while both consumers remain | Low; expansion selection and jumps need tests |
| [conform.nvim](#conformnvim) | Formatter chaining and range/manual formatting | vim.lsp.buf.format / formatprg | Keep; preserve formatting on save as requested; repair Helm guard | High: chaining, project policy, CLI/LSP fallback |
| [doing.nvim](#doingnvim) | Task reminders and winbar | No equivalent task store; text buffer possible | Keep provisionally; ask about workflow and data | Medium: preserve task persistence and shortcuts |
| [dressing.nvim](#dressingnvim) | Floating input and selection UI | vim.ui.input/select defaults | Replace archived UI layer; trial native first, Snacks input if useful | Medium: selection UI and Nerdy integration |
| [friendly-snippets](#friendly-snippets) | Community VS Code snippet collection | No equivalent collection in core | Keep if snippets are useful | Low: collection is separate from engine |
| [gitsigns.nvim](#gitsignsnvim) | Git signs, hunks, blame and diff actions | Git CLI + diff buffers | Keep; verify current hunk APIs and minimum version | High: hunk staging/reset, textobject, blame |
| [indent-blankline.nvim](#indent-blanklinenvim) | Indent guides | listchars shows whitespace, not equivalent guides | Keep provisionally; visual preference decision | Low: native differs visually; Snacks indent optional |
| [lazy.nvim](#lazynvim) | Plugin install, lock, loading and builds | vim.pack | Confirmed: keep with lazy=false; foundation manager installed | Low for retention; preserve explicit dependencies and build handling |
| [lazygit.nvim](#lazygitnvim) | Floating LazyGit launcher and file filters | terminal running lazygit | Trial small native terminal wrapper; retain if filters/worktree behavior matter | Medium: cwd, focus, reload and exit handling |
| [lspkind.nvim](#lspkindnvim) | Completion kind pictograms | Plain LSP kind text | Optional; keep during completion baseline | Low: presentation only |
| [lualine.nvim](#lualinenvim) | Statusline, encoding and lazy update indicator | statusline expression | Keep initially; decouple lazy.status if manager changes | Medium: status rendering and redraw correctness |
| [mason-lspconfig.nvim](#mason-lspconfignvim) | Map Mason packages to LSP configs and enable servers | vim.lsp.enable plus explicit package setup | Keep with Mason if desired; replace bulk enable list with explicit languages | Medium: installation/activation separation |
| [mason-tool-installer.nvim](#mason-tool-installernvim) | Automatic formatter/linter provisioning | Documented optional setup command | Exclude from ordinary startup; decide optional installer later | Low–medium: explicit reproducible package manifest |
| [mason.nvim](#masonnvim) | Download and expose external developer tools | System or project package managers | Keep as optional tool installer, never mandatory startup | Medium: portability, paths, versions, package availability |
| [nerdy.nvim](#nerdynvim) | Nerd Font glyph picker and Telescope extension | Glyph reference text / digraphs not equivalent | Optional; retain if glyph picker used, repair dependency order | Low–medium: picker replacement and font support |
| [nvim-autopairs](#nvim-autopairs) | Automatic delimiters, Tree-sitter checks and cmp confirmation hook | Insert mappings / manual delimiters | Keep; explicitly test CR interaction with completion | Medium: undo, quotes, parser checks, completion integration |
| [nvim-cmp](#nvim-cmp) | LSP, snippets, path and buffer completion menu | vim.lsp.completion + built-in completion | Keep first; compare native and stable Blink in focused trial | High: insert keys, menu selection, sources and snippets |
| [nvim-jdtls](#nvim-jdtls) | Java LSP extensions and workspace handling | vim.lsp.start for basic JDTLS | Defer until Java priority confirmed; fix broken setup if retained | High: JDKs, project roots, workspace directories, optional debug |
| [nvim-lint](#nvim-lint) | Asynchronous external lint diagnostics | makeprg/errorformat + quickfix; LSP diagnostics | Keep only for nonduplicated CLI diagnostics; fix sh mapping | Medium: tool policy, triggers, debounce, namespaces |
| [nvim-lspconfig](#nvim-lspconfig) | Maintained language-server definitions | vim.lsp.config/enable APIs | Keep definitions with native APIs; no legacy setup loop | High if replacing definitions manually |
| [nvim-surround](#nvim-surround) | Add/delete/change surrounding delimiters | Manual operators and textobjects | Keep | Medium: ys/ds/cs, repeat and visual behavior |
| [nvim-tree.lua](#nvim-treelua) | File tree and Git decorations | netrw | Keep first; netrw trial only if desired | Medium–high: tree-local keys, operations, cwd semantics |
| [nvim-treesitter](#nvim-treesitter) | Legacy parser installer, queries, highlights and selection | vim.treesitter.start; core does not supply every parser | Migrate to supported main API with textobjects; explicit parser setup | High: incompatible rewrite, parsers/queries/version matrix |
| [nvim-treesitter-textobjects](#nvim-treesitter-textobjects) | Syntax selections, swaps, motions and repeat | Native textobjects cover only some syntax structures | Migrate with Tree-sitter; repair missing load path and module typo | High: full key parity and query coverage |
| [nvim-ts-autotag](#nvim-ts-autotag) | Auto-close and rename HTML-like tags | Manual tag editing | Optional for web workflows; keep if used | Medium: embedded languages and parser compatibility |
| [nvim-ts-context-commentstring](#nvim-ts-context-commentstring) | Comment syntax for embedded languages | Native commenting plus context integration | Keep only where embedded-language tests need it | Medium: context selection must match parser injections |
| [nvim-web-devicons](#nvim-web-devicons) | Filetype icons for tree, picker, tabs and status | Plain text labels | Keep while UI consumers remain | Low: appearance and shared dependency |
| [onedark.nvim](#onedarknvim) | Dark theme with custom cursor/column highlights | Built-in colorschemes | Keep familiar appearance first; validate obsolete options | Low–medium: highlight names and UI integrations |
| [plenary.nvim](#plenarynvim) | Shared async/path/log utilities | vim.system, vim.fs, vim.uv and other core APIs | Contain temporarily for pinned Telescope/todo; remove only after consumer migration | High: transitive library; no global deprecated-helper shim |
| [substitute.nvim](#substitutenvim) | Register-based substitution operators | Visual put / editing operators | Keep initially; user-facing s/S behavior differs from core | Medium: register preservation, repeat and motion semantics |
| [telescope-fzf-native.nvim](#telescope-fzf-nativenvim) | Compiled fuzzy sorting for Telescope | Telescope Lua sorter; vim.fn.matchfuzzy is not a drop-in | Keep optional with checked build and graceful fallback | Low–medium: build validation and platform toolchain |
| [telescope.nvim](#telescopenvim) | File/text/help/buffer/LSP/glyph pickers | find, grep, quickfix, native LSP navigation | Keep initially if compatibility repair is small; evaluate newer branch separately | High: many mappings, extension APIs, preview and Plenary coupling |
| [todo-comments.nvim](#todo-commentsnvim) | Highlight and search TODO markers; next/previous TODO | Search/grep and quickfix | Keep if TODO search useful; dependency ties to Plenary | Medium: keyword semantics, highlighting, picker integration |
| [trouble.nvim](#troublenvim) | Workspace diagnostics, symbols, LSP and list views | Quickfix/location list / native diagnostics | Keep first; demonstrate native alternatives before removal | Medium: view filtering, preview and local actions |
| [vim-fugitive](#vim-fugitive) | Git status, diff, merge and rebase workflow | Git CLI in terminal / diffget | Keep; review destructive bindings and gd prefix collision | High: preserve Git-buffer and merge behavior |
| [vim-maximizer](#vim-maximizer) | Toggle maximized split and restore layout | wincmd plus winrestcmd | Trial small native implementation or keep stable plugin | Medium: nested layouts, closed windows and restoration |
| [vim-tmux-navigator](#vim-tmux-navigator) | Navigate Neovim splits and tmux panes | wincmd for editor splits only | Keep only if tmux integration matters; native fallback for splits | Low without tmux, medium with tmux |
| [which-key.nvim](#which-keynvim) | Discover leader/operator mappings | Built-in mapping display / command help | Keep; document prefix delays and conflicts | Medium: discoverability and local context |

## Findings and architecture implications

1. **Tree-sitter migration is necessary for a supported baseline.** The installed master README explicitly excludes Neovim 0.12 and supports 0.10/0.11; this machine is 0.13. Both installer and textobjects master branches are frozen. Current [main documentation](https://github.com/nvim-treesitter/nvim-treesitter/blob/main/README.md) calls it an incompatible rewrite, requires Neovim 0.12+, CLI 0.26.1+ and a compiler, and says not to lazy-load it. Move parsers, queries, highlighting, indentation, selection and textobjects together. The live parser list omits Terraform, Python and Go despite their priority.
2. **Java is demonstrably broken at the source level.** The syntax-only check reports an unclosed table in ftplugin/java.lua. after/plugin/jdtls-java-ft.lua calls jdtls.jdtls_setup, which is absent from the installed plugin. The ftplugin includes Linux JDK paths. Do not copy this setup into the candidate; Java can remain deferred unless needed.
3. **The Helm formatter guard is misplaced.** In the pinned Conform implementation filter is an LSP-client filter, not a buffer-wide skip predicate. CLI formatters run independently of it. lsp_fallback remains supported by compatibility code, so it is not itself a confirmed failure. Use a format_on_save function returning nil for protected buffers, plus an equivalent manual guard and robust Helm detection. Also test noncurrent-buffer save handling: the current guard reads buffer 0.
4. **Shell tool filetypes mismatch normal detection.** The configured formatter/linter keys are bash; ordinary .sh files detect as sh. Use observed filetypes and explicit policy for zsh; bash parsing is not proof of complete zsh grammar compatibility.
5. **Completion capabilities need verification.** cmp-nvim-lsp is installed, but no default_capabilities call was found in the live source. Do not assume installing the source augments every server. Wire and test capabilities explicitly with the chosen completion system.
6. **Textobject intent is not effective setup.** The config calls nvim-treesitter.config (singular), which is absent in the installed Tree-sitter checkout. lazy=true has no declared event/command/key trigger. No live custom ecma query file matches its comment. Preserve documented keys while establishing which operations actually worked.
7. **Startup order has implicit dependencies.** Telescope loads Nerdy's extension before Telescope setup, but Nerdy is command-loaded and depends back on Telescope. The current specs omit a direct Telescope→Nerdy edge. lualine uses lazy.status; autopairs explicitly depends on cmp and registers its confirmation callback. These are migration dependencies beyond lockfile counts.
8. **The Plenary problem is transitive.** [Upstream retirement notice](https://github.com/nvim-lua/plenary.nvim) ended critical fixes on 30 June 2026. Pinned Telescope still imports it extensively; todo-comments also requires it. LazyGit declares it for optional floating decoration/fallback. Alpha's dashboard theme does not imply the theta theme dependency. Autopairs/autotag have conditional debugging references. Do not remove it until each actual consumer is migrated. [Telescope PR 3647](https://github.com/nvim-telescope/telescope.nvim/pull/3647) was superseded by stacked work on next, not merged as proof of independence for the selected master pin.
9. **Dressing is archived.** Its [upstream README](https://github.com/stevearc/dressing.nvim) recommends Snacks for vim.ui interfaces. Trial native interfaces first; a focused Snacks input/select choice needs workflow testing. Do not install the entire Snacks feature set by default.
10. **Diagnostics need a per-language owner.** Mason's ensure list duplicates vimls and includes overlapping SQL/Markdown/JS services. tflint is configured as both LSP and nvim-lint; Python has Pyright, Ruff and pylint roles to define. Not every overlap is duplication, but no bulk activation should be carried forward without a policy. yamllint/flake8/ansible-lint are installed by the tool list without corresponding nvim-lint configuration.
11. **Key collisions require scope-aware review.** Space-d prefixes Doing's Space-da/dn/de/dt; gd prefixes Fugitive gdh/gdl; Trouble and explorer buffers legitimately override global editing keys. [The keymap report](keybinding-audit.md) distinguishes exact collisions, prefix delays, builtin overrides and intentional local behavior.
12. **Native builds are optional features with failure paths.** Telescope fzf is loaded unconditionally today. Check the build before extension load and fall back to the Lua sorter. LuaSnip jsregexp and parser outputs also require separate recovery instructions; plugin Git pins alone cannot reproduce compiled artifacts.

## Completion and UI options for discussion

Keep nvim-cmp during the first behavior-preserving profile. A later bounded comparison should cover native LSP completion plus vim.snippet, and stable Blink with the same LSP/path/buffer/snippet tasks and insert keys. [Blink's current main README](https://github.com/saghen/blink.cmp) warns that v2 has breaking changes and recommends the v1 line for stable use; v2 adds blink.lib. Do not follow unpinned main or assume fewer top-level specs means fewer build/runtime dependencies.

[Snacks](https://github.com/folke/snacks.nvim) offers input, picker, explorer, indent, dashboard and LazyGit components. Consider a component only when it fixes a demonstrated problem, such as archived Dressing or a need to eliminate the remaining Plenary consumers. Keeping Telescope initially avoids changing search, glyph and LSP picker workflows simultaneously with the manager.

## Validation boundary

This is a comprehensive source and maintenance audit with focused isolated checks, not acceptance of a working replacement. Manager fixtures and targeted source checks are recorded separately. Interactive WezTerm, Linux, WSL2, real language-server completion/navigation, all parser combinations, all plugin UI behavior and tool reinstalls remain acceptance work for incremental implementation. No migration, removal, tool installation or live-profile cutover has been performed.

## Maintenance overview

Checked 2026-12-14. API last-push is not a release date or compatibility guarantee.

| Plugin | State | Last push | Default branch | Evidence |
|---|---|---|---|---|
| Comment.nvim | Not archived; maintenance assurance unknown | 2024-08-19 | master | [repository](https://github.com/numToStr/Comment.nvim) / [API](https://api.github.com/repos/numToStr/Comment.nvim) |
| LuaSnip | Not archived; maintenance assurance unknown | 2026-12-09 | master | [repository](https://github.com/L3MON4D3/LuaSnip) / [API](https://api.github.com/repos/L3MON4D3/LuaSnip) |
| alpha-nvim | Not archived; maintenance assurance unknown | 2026-12-10 | main | [repository](https://github.com/goolord/alpha-nvim) / [API](https://api.github.com/repos/goolord/alpha-nvim) |
| auto-session | Not archived; maintenance assurance unknown | 2026-09-22 | main | [repository](https://github.com/rmagatti/auto-session) / [API](https://api.github.com/repos/rmagatti/auto-session) |
| bufferline.nvim | Not archived; maintenance assurance unknown | 2025-01-14 | main | [repository](https://github.com/akinsho/bufferline.nvim) / [API](https://api.github.com/repos/akinsho/bufferline.nvim) |
| cmp-buffer | Not archived; maintenance assurance unknown | 2025-04-01 | main | [repository](https://github.com/hrsh7th/cmp-buffer) / [API](https://api.github.com/repos/hrsh7th/cmp-buffer) |
| cmp-nvim-lsp | Not archived; maintenance assurance unknown | 2026-11-05 | main | [repository](https://github.com/hrsh7th/cmp-nvim-lsp) / [API](https://api.github.com/repos/hrsh7th/cmp-nvim-lsp) |
| cmp-path | Not archived; maintenance assurance unknown | 2025-07-30 | main | [repository](https://github.com/hrsh7th/cmp-path) / [API](https://api.github.com/repos/hrsh7th/cmp-path) |
| cmp_luasnip | Not archived; maintenance assurance unknown | 2024-11-04 | master | [repository](https://github.com/saadparwaiz1/cmp_luasnip) / [API](https://api.github.com/repos/saadparwaiz1/cmp_luasnip) |
| conform.nvim | Not archived; maintenance assurance unknown | 2026-12-13 | master | [repository](https://github.com/stevearc/conform.nvim) / [API](https://api.github.com/repos/stevearc/conform.nvim) |
| doing.nvim | Not archived; maintenance assurance unknown | 2026-01-19 | main | [repository](https://github.com/Hashino/doing.nvim) / [API](https://api.github.com/repos/Hashino/doing.nvim) |
| dressing.nvim | Archived | 2025-02-12 | master | [repository](https://github.com/stevearc/dressing.nvim) / [API](https://api.github.com/repos/stevearc/dressing.nvim) |
| friendly-snippets | Not archived; maintenance assurance unknown | 2026-11-08 | main | [repository](https://github.com/rafamadriz/friendly-snippets) / [API](https://api.github.com/repos/rafamadriz/friendly-snippets) |
| gitsigns.nvim | Not archived; maintenance assurance unknown | 2026-12-14 | main | [repository](https://github.com/lewis6991/gitsigns.nvim) / [API](https://api.github.com/repos/lewis6991/gitsigns.nvim) |
| indent-blankline.nvim | Not archived; maintenance assurance unknown | 2026-12-02 | master | [repository](https://github.com/lukas-reineke/indent-blankline.nvim) / [API](https://api.github.com/repos/lukas-reineke/indent-blankline.nvim) |
| lazy.nvim | Not archived; maintenance assurance unknown | 2026-06-29 | main | [repository](https://github.com/folke/lazy.nvim) / [API](https://api.github.com/repos/folke/lazy.nvim) |
| lazygit.nvim | Not archived; maintenance assurance unknown | 2026-11-20 | main | [repository](https://github.com/kdheepak/lazygit.nvim) / [API](https://api.github.com/repos/kdheepak/lazygit.nvim) |
| lspkind.nvim | Not archived; maintenance assurance unknown | 2026-01-29 | master | [repository](https://github.com/onsails/lspkind.nvim) / [API](https://api.github.com/repos/onsails/lspkind.nvim) |
| lualine.nvim | Not archived; maintenance assurance unknown | 2026-05-31 | master | [repository](https://github.com/nvim-lualine/lualine.nvim) / [API](https://api.github.com/repos/nvim-lualine/lualine.nvim) |
| mason-lspconfig.nvim | Not archived; maintenance assurance unknown | 2026-12-14 | main | [repository](https://github.com/mason-org/mason-lspconfig.nvim) / [API](https://api.github.com/repos/mason-org/mason-lspconfig.nvim) |
| mason-tool-installer.nvim | Not archived; maintenance assurance unknown | 2026-01-22 | main | [repository](https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim) / [API](https://api.github.com/repos/WhoIsSethDaniel/mason-tool-installer.nvim) |
| mason.nvim | Not archived; maintenance assurance unknown | 2026-06-19 | main | [repository](https://github.com/mason-org/mason.nvim) / [API](https://api.github.com/repos/mason-org/mason.nvim) |
| nerdy.nvim | Not archived; maintenance assurance unknown | 2026-10-02 | main | [repository](https://github.com/2KAbhishek/nerdy.nvim) / [API](https://api.github.com/repos/2KAbhishek/nerdy.nvim) |
| nvim-autopairs | Not archived; maintenance assurance unknown | 2026-10-10 | master | [repository](https://github.com/windwp/nvim-autopairs) / [API](https://api.github.com/repos/windwp/nvim-autopairs) |
| nvim-cmp | Not archived; maintenance assurance unknown | 2026-11-05 | main | [repository](https://github.com/hrsh7th/nvim-cmp) / [API](https://api.github.com/repos/hrsh7th/nvim-cmp) |
| nvim-jdtls | Not archived; maintenance assurance unknown | 2026-05-20 | master | [repository](https://github.com/mfussenegger/nvim-jdtls) / [API](https://api.github.com/repos/mfussenegger/nvim-jdtls) |
| nvim-lint | Not archived; maintenance assurance unknown | 2026-12-13 | master | [repository](https://github.com/mfussenegger/nvim-lint) / [API](https://api.github.com/repos/mfussenegger/nvim-lint) |
| nvim-lspconfig | Not archived; maintenance assurance unknown | 2026-12-14 | master | [repository](https://github.com/neovim/nvim-lspconfig) / [API](https://api.github.com/repos/neovim/nvim-lspconfig) |
| nvim-surround | Not archived; maintenance assurance unknown | 2026-06-08 | main | [repository](https://github.com/kylechui/nvim-surround) / [API](https://api.github.com/repos/kylechui/nvim-surround) |
| nvim-tree.lua | Not archived; maintenance assurance unknown | 2026-12-14 | master | [repository](https://github.com/nvim-tree/nvim-tree.lua) / [API](https://api.github.com/repos/nvim-tree/nvim-tree.lua) |
| nvim-treesitter | Locked master branch frozen; main developed separately | 2026-12-12 | main | [repository](https://github.com/nvim-treesitter/nvim-treesitter) / [API](https://api.github.com/repos/nvim-treesitter/nvim-treesitter) |
| nvim-treesitter-textobjects | Locked master branch frozen; main developed separately | 2026-09-03 | main | [repository](https://github.com/nvim-treesitter/nvim-treesitter-textobjects) / [API](https://api.github.com/repos/nvim-treesitter/nvim-treesitter-textobjects) |
| nvim-ts-autotag | Not archived; maintenance assurance unknown | 2026-12-13 | main | [repository](https://github.com/windwp/nvim-ts-autotag) / [API](https://api.github.com/repos/windwp/nvim-ts-autotag) |
| nvim-ts-context-commentstring | Not archived; maintenance assurance unknown | 2026-04-04 | main | [repository](https://github.com/JoosepAlviste/nvim-ts-context-commentstring) / [API](https://api.github.com/repos/JoosepAlviste/nvim-ts-context-commentstring) |
| nvim-web-devicons | Not archived; maintenance assurance unknown | 2026-12-14 | master | [repository](https://github.com/nvim-tree/nvim-web-devicons) / [API](https://api.github.com/repos/nvim-tree/nvim-web-devicons) |
| onedark.nvim | Not archived; maintenance assurance unknown | 2026-12-14 | master | [repository](https://github.com/navarasu/onedark.nvim) / [API](https://api.github.com/repos/navarasu/onedark.nvim) |
| plenary.nvim | Retired by maintainer notice; critical-fix window ended 2026-06-30 | 2026-04-10 | master | [repository](https://github.com/nvim-lua/plenary.nvim) / [API](https://api.github.com/repos/nvim-lua/plenary.nvim) |
| substitute.nvim | Not archived; maintenance assurance unknown | 2026-02-17 | main | [repository](https://github.com/gbprod/substitute.nvim) / [API](https://api.github.com/repos/gbprod/substitute.nvim) |
| telescope-fzf-native.nvim | Not archived; maintenance assurance unknown | 2026-05-06 | main | [repository](https://github.com/nvim-telescope/telescope-fzf-native.nvim) / [API](https://api.github.com/repos/nvim-telescope/telescope-fzf-native.nvim) |
| telescope.nvim | Not archived; maintenance assurance unknown | 2026-12-10 | master | [repository](https://github.com/nvim-telescope/telescope.nvim) / [API](https://api.github.com/repos/nvim-telescope/telescope.nvim) |
| todo-comments.nvim | Not archived; maintenance assurance unknown | 2025-11-10 | main | [repository](https://github.com/folke/todo-comments.nvim) / [API](https://api.github.com/repos/folke/todo-comments.nvim) |
| trouble.nvim | Not archived; maintenance assurance unknown | 2026-12-08 | main | [repository](https://github.com/folke/trouble.nvim) / [API](https://api.github.com/repos/folke/trouble.nvim) |
| vim-fugitive | Not archived; maintenance assurance unknown | 2026-03-07 | master | [repository](https://github.com/tpope/vim-fugitive) / [API](https://api.github.com/repos/tpope/vim-fugitive) |
| vim-maximizer | Not archived; maintenance assurance unknown | 2022-03-10 | master | [repository](https://github.com/szw/vim-maximizer) / [API](https://api.github.com/repos/szw/vim-maximizer) |
| vim-tmux-navigator | Not archived; maintenance assurance unknown | 2026-11-18 | master | [repository](https://github.com/christoomey/vim-tmux-navigator) / [API](https://api.github.com/repos/christoomey/vim-tmux-navigator) |
| which-key.nvim | Not archived; maintenance assurance unknown | 2025-10-28 | main | [repository](https://github.com/folke/which-key.nvim) / [API](https://api.github.com/repos/folke/which-key.nvim) |

## Per-plugin evidence

Declared edges below are normalized from dependency tables, not all implicit runtime consumers. Source-file key lists can include sibling/dependency declarations; the keymap report records exact contexts.

## Comment.nvim

Comment operators, block comments and embedded-language hook. Actual usage: **unknown**.

- Observed revision: `e30b7f2008e52442154b66f7c519bfd2f1e32acb` on `master`; installed HEAD matched. Local revision date: 2024-06-09T23:53:40+05:30 feat(ft): added `cue` support (#462).
- Source configuration: `lua/randall/plugins/comment.lua`.
- Declared dependencies: nvim-ts-context-commentstring. Declared consumers: none.
- Loading/build/version declarations: event=['BufReadPre', 'BufNewFile'].
- Explicit keys in associated source: none; see plugin defaults and consumer mappings.
- External requirements: Parsers for context hook.
- Maintenance checked 2026-12-14: Not archived; maintenance assurance unknown. Most recent repository push 2024-08-19; default branch `master`. [Repository](https://github.com/numToStr/Comment.nvim); [metadata](https://api.github.com/repos/numToStr/Comment.nvim); [pinned README](https://github.com/numToStr/Comment.nvim/blob/e30b7f2008e52442154b66f7c519bfd2f1e32acb/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: Native gc/gcc; block and extra commands need parity checks.
- Proposal: Trial native commenting; retain until block/embedded tests pass. Replacement cost: Medium: gb/gbc/gco/gcO/gcA and mixed languages.

## LuaSnip

Snippet engine used by cmp. Actual usage: **unknown**.

- Observed revision: `642b0c595e11608b4c18219e93b88d7637af27bc` on `master`; installed HEAD matched. Local revision date: 2026-03-21T10:58:46Z Auto generate docs.
- Source configuration: `lua/randall/plugins/nvim-cmp.lua`.
- Declared dependencies: none. Declared consumers: nvim-cmp.
- Loading/build/version declarations: build=make install_jsregexp; version=v2.*.
- Explicit keys in associated source: none; see plugin defaults and consumer mappings.
- External requirements: make and C toolchain for optional jsregexp.
- Maintenance checked 2026-12-14: Not archived; maintenance assurance unknown. Most recent repository push 2026-12-09; default branch `master`. [Repository](https://github.com/L3MON4D3/LuaSnip); [metadata](https://api.github.com/repos/L3MON4D3/LuaSnip); [pinned README](https://github.com/L3MON4D3/LuaSnip/blob/642b0c595e11608b4c18219e93b88d7637af27bc/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: vim.snippet.
- Proposal: Retain with cmp; reassess after completion trial. Replacement cost: Medium: snippet compatibility and expansion/jump behavior.

## alpha-nvim

Startup dashboard with familiar launch shortcuts. Actual usage: **unknown**.

- Observed revision: `764cb9e230ac64c22074085a89dfc2b59ef42ea0` on `main`; installed HEAD matched. Local revision date: 2026-12-10T15:43:52-05:00 fix: add compatibility patch for nvim-0.13 deprecating `vim.F.if_nil` (#349).
- Source configuration: `lua/randall/plugins/alpha.lua`.
- Declared dependencies: none. Declared consumers: none.
- Loading/build/version declarations: event=VimEnter.
- Explicit keys in associated source: none; see plugin defaults and consumer mappings.
- External requirements: None.
- Maintenance checked 2026-12-14: Not archived; maintenance assurance unknown. Most recent repository push 2026-12-10; default branch `main`. [Repository](https://github.com/goolord/alpha-nvim); [metadata](https://api.github.com/repos/goolord/alpha-nvim); [pinned README](https://github.com/goolord/alpha-nvim/blob/764cb9e230ac64c22074085a89dfc2b59ef42ea0/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: Empty buffer plus commands.
- Proposal: Keep initially; optional by preference. Replacement cost: Low: recreate six launch actions.

## auto-session

Save/restore sessions per working directory. Actual usage: **unknown**.

- Observed revision: `02a5588f677970a9bc784115c62bef9e5855499b` on `main`; installed HEAD matched. Local revision date: 2026-09-08T10:17:45-07:00 Merge pull request #541 from cameronr/shada.
- Source configuration: `lua/randall/plugins/auto-session.lua`.
- Declared dependencies: none. Declared consumers: none.
- Loading/build/version declarations: Startup by default, or loaded through parent dependency; see parents below..
- Explicit keys in associated source: `<leader>wr`, `<leader>ws`.
- External requirements: None.
- Maintenance checked 2026-12-14: Not archived; maintenance assurance unknown. Most recent repository push 2026-09-22; default branch `main`. [Repository](https://github.com/rmagatti/auto-session); [metadata](https://api.github.com/repos/rmagatti/auto-session); [pinned README](https://github.com/rmagatti/auto-session/blob/02a5588f677970a9bc784115c62bef9e5855499b/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: mksession/source.
- Proposal: Keep initially with candidate-only storage. Replacement cost: Medium: exclusions, trust, cwd and restore lifecycle.

## bufferline.nvim

Tab-page display, configured in tabs mode. Actual usage: **unknown**.

- Observed revision: `655133c3b4c3e5e05ec549b9f8cc2894ac6f51b3` on `main`; installed HEAD matched. Local revision date: 2025-01-14T16:02:39Z chore(main): release 4.9.1 (#992).
- Source configuration: `lua/randall/plugins/bufferline.lua`.
- Declared dependencies: nvim-web-devicons. Declared consumers: none.
- Loading/build/version declarations: Startup by default, or loaded through parent dependency; see parents below..
- Explicit keys in associated source: none; see plugin defaults and consumer mappings.
- External requirements: Nerd Font for icons.
- Maintenance checked 2026-12-14: Not archived; maintenance assurance unknown. Most recent repository push 2025-01-14; default branch `main`. [Repository](https://github.com/akinsho/bufferline.nvim); [metadata](https://api.github.com/repos/akinsho/bufferline.nvim); [pinned README](https://github.com/akinsho/bufferline.nvim/blob/655133c3b4c3e5e05ec549b9f8cc2894ac6f51b3/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: tabline / showtabline.
- Proposal: Trial native tabline; preserve tab workflow. Replacement cost: Low–medium: visual parity, fix deprecated helper if retained.

## cmp-buffer

Completion from buffer words. Actual usage: **unknown**.

- Observed revision: `b74fab3656eea9de20a9b8116afa3cfc4ec09657` on `main`; installed HEAD matched. Local revision date: 2025-04-01T17:46:25+09:00 Revert "don't use deprecated functions".
- Source configuration: `lua/randall/plugins/nvim-cmp.lua`.
- Declared dependencies: none. Declared consumers: nvim-cmp.
- Loading/build/version declarations: Startup by default, or loaded through parent dependency; see parents below..
- Explicit keys in associated source: none; see plugin defaults and consumer mappings.
- External requirements: None.
- Maintenance checked 2026-12-14: Not archived; maintenance assurance unknown. Most recent repository push 2025-04-01; default branch `main`. [Repository](https://github.com/hrsh7th/cmp-buffer); [metadata](https://api.github.com/repos/hrsh7th/cmp-buffer); [pinned README](https://github.com/hrsh7th/cmp-buffer/blob/b74fab3656eea9de20a9b8116afa3cfc4ec09657/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: Built-in keyword completion.
- Proposal: Keep with cmp; fold into alternative if chosen. Replacement cost: Low in isolation; coupled to engine decision.

## cmp-nvim-lsp

Completion capability adapter and LSP source. Actual usage: **unknown**.

- Observed revision: `cd4ee08a988deb47ac3726f418fb27fe1a95729d` on `main`; installed HEAD matched. Local revision date: 2026-11-05T18:59:24+09:00 Fix contextSupport override key (#91) (#92).
- Source configuration: `lua/randall/plugins/nvim-cmp.lua`.
- Declared dependencies: none. Declared consumers: nvim-cmp.
- Loading/build/version declarations: Startup by default, or loaded through parent dependency; see parents below..
- Explicit keys in associated source: none; see plugin defaults and consumer mappings.
- External requirements: Language-server executables.
- Maintenance checked 2026-12-14: Not archived; maintenance assurance unknown. Most recent repository push 2026-11-05; default branch `main`. [Repository](https://github.com/hrsh7th/cmp-nvim-lsp); [metadata](https://api.github.com/repos/hrsh7th/cmp-nvim-lsp); [pinned README](https://github.com/hrsh7th/cmp-nvim-lsp/blob/cd4ee08a988deb47ac3726f418fb27fe1a95729d/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: vim.lsp.completion.
- Proposal: Keep with cmp; explicitly configure capabilities. Replacement cost: Medium: verify client capabilities, snippet support.

## cmp-path

Filesystem path completion source. Actual usage: **unknown**.

- Observed revision: `c642487086dbd9a93160e1679a1327be111cbc25` on `main`; installed HEAD matched. Local revision date: 2025-07-30T12:07:41+09:00 Merge pull request #91 from UnaTried/patch-1.
- Source configuration: `lua/randall/plugins/nvim-cmp.lua`.
- Declared dependencies: none. Declared consumers: nvim-cmp.
- Loading/build/version declarations: Startup by default, or loaded through parent dependency; see parents below..
- Explicit keys in associated source: none; see plugin defaults and consumer mappings.
- External requirements: None.
- Maintenance checked 2026-12-14: Not archived; maintenance assurance unknown. Most recent repository push 2025-07-30; default branch `main`. [Repository](https://github.com/hrsh7th/cmp-path); [metadata](https://api.github.com/repos/hrsh7th/cmp-path); [pinned README](https://github.com/hrsh7th/cmp-path/blob/c642487086dbd9a93160e1679a1327be111cbc25/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: Built-in file completion.
- Proposal: Keep with cmp. Replacement cost: Low; preserve mixed-source menu behavior.

## cmp_luasnip

Bridge LuaSnip to cmp menu. Actual usage: **unknown**.

- Observed revision: `98d9cb5c2c38532bd9bdb481067b20fea8f32e90` on `master`; installed HEAD matched. Local revision date: 2024-11-04T07:58:29Z Merge pull request #65 from aarondill/master.
- Source configuration: `lua/randall/plugins/nvim-cmp.lua`.
- Declared dependencies: none. Declared consumers: nvim-cmp.
- Loading/build/version declarations: Startup by default, or loaded through parent dependency; see parents below..
- Explicit keys in associated source: none; see plugin defaults and consumer mappings.
- External requirements: None.
- Maintenance checked 2026-12-14: Not archived; maintenance assurance unknown. Most recent repository push 2024-11-04; default branch `master`. [Repository](https://github.com/saadparwaiz1/cmp_luasnip); [metadata](https://api.github.com/repos/saadparwaiz1/cmp_luasnip); [pinned README](https://github.com/saadparwaiz1/cmp_luasnip/blob/98d9cb5c2c38532bd9bdb481067b20fea8f32e90/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: vim.snippet plus native completion glue.
- Proposal: Keep only while both consumers remain. Replacement cost: Low; expansion selection and jumps need tests.

## conform.nvim

Formatter chaining and range/manual formatting. Actual usage: **unknown**.

- Observed revision: `d016443b1275c990cb7b278777e1129ee403191f` on `master`; installed HEAD matched. Local revision date: 2026-12-13T07:30:27-08:00 fix(docformatter): don't use a hidden temp file (#917).
- Source configuration: `lua/randall/plugins/formatting.lua`.
- Declared dependencies: none. Declared consumers: none.
- Loading/build/version declarations: event=['BufReadPre', 'BufNewFile'].
- Explicit keys in associated source: `<leader>mp`.
- External requirements: prettier, stylua, isort, black, shfmt; optional LSP formatters.
- Maintenance checked 2026-12-14: Not archived; maintenance assurance unknown. Most recent repository push 2026-12-13; default branch `master`. [Repository](https://github.com/stevearc/conform.nvim); [metadata](https://api.github.com/repos/stevearc/conform.nvim); [pinned README](https://github.com/stevearc/conform.nvim/blob/d016443b1275c990cb7b278777e1129ee403191f/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: vim.lsp.buf.format / formatprg.
- Proposal: Keep; preserve formatting on save as requested; repair Helm guard. Replacement cost: High: chaining, project policy, CLI/LSP fallback.

## doing.nvim

Task reminders and winbar. Actual usage: **unknown**.

- Observed revision: `83a0b110d9b6655172695238e066e2e513e78aaf` on `main`; installed HEAD matched. Local revision date: 2026-01-19T03:09:15-03:00 Merge branch 'main' of https://github.com/Hashino/doing.nvim.
- Source configuration: `lua/randall/plugins/adhd.lua`.
- Declared dependencies: none. Declared consumers: none.
- Loading/build/version declarations: keys=['<leader>da', '<leader>dn', '<leader>de', '<leader>dt']; lazy=False.
- Explicit keys in associated source: `<leader>da`, `<leader>de`, `<leader>dn`, `<leader>dt`.
- External requirements: None.
- Maintenance checked 2026-12-14: Not archived; maintenance assurance unknown. Most recent repository push 2026-01-19; default branch `main`. [Repository](https://github.com/Hashino/doing.nvim); [metadata](https://api.github.com/repos/Hashino/doing.nvim); [pinned README](https://github.com/Hashino/doing.nvim/blob/83a0b110d9b6655172695238e066e2e513e78aaf/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: No equivalent task store; text buffer possible.
- Proposal: Keep provisionally; ask about workflow and data. Replacement cost: Medium: preserve task persistence and shortcuts.

## dressing.nvim

Floating input and selection UI. Actual usage: **unknown**.

- Observed revision: `2d7c2db2507fa3c4956142ee607431ddb2828639` on `master`; installed HEAD matched. Local revision date: 2025-02-12T09:34:01-08:00 doc: add note about archival.
- Source configuration: `lua/randall/plugins/dressing.lua`, `lua/randall/plugins/nerdy-nvim.lua`.
- Declared dependencies: none. Declared consumers: nerdy.nvim.
- Loading/build/version declarations: event=VeryLazy.
- Explicit keys in associated source: none; see plugin defaults and consumer mappings.
- External requirements: None.
- Maintenance checked 2026-12-14: Archived. Most recent repository push 2025-02-12; default branch `master`. [Repository](https://github.com/stevearc/dressing.nvim); [metadata](https://api.github.com/repos/stevearc/dressing.nvim); [pinned README](https://github.com/stevearc/dressing.nvim/blob/2d7c2db2507fa3c4956142ee607431ddb2828639/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: vim.ui.input/select defaults.
- Proposal: Replace archived UI layer; trial native first, Snacks input if useful. Replacement cost: Medium: selection UI and Nerdy integration.

## friendly-snippets

Community VS Code snippet collection. Actual usage: **unknown**.

- Observed revision: `7a1c9f7897a4eb078b157a04c7af81e5869215b1` on `main`; installed HEAD matched. Local revision date: 2026-11-08T19:36:45-03:00 Merge pull request #644 from 4strodev/fix/javadoc-scaffold.
- Source configuration: `lua/randall/plugins/nvim-cmp.lua`.
- Declared dependencies: none. Declared consumers: nvim-cmp.
- Loading/build/version declarations: Startup by default, or loaded through parent dependency; see parents below..
- Explicit keys in associated source: none; see plugin defaults and consumer mappings.
- External requirements: None.
- Maintenance checked 2026-12-14: Not archived; maintenance assurance unknown. Most recent repository push 2026-11-08; default branch `main`. [Repository](https://github.com/rafamadriz/friendly-snippets); [metadata](https://api.github.com/repos/rafamadriz/friendly-snippets); [pinned README](https://github.com/rafamadriz/friendly-snippets/blob/7a1c9f7897a4eb078b157a04c7af81e5869215b1/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: No equivalent collection in core.
- Proposal: Keep if snippets are useful. Replacement cost: Low: collection is separate from engine.

## gitsigns.nvim

Git signs, hunks, blame and diff actions. Actual usage: **unknown**.

- Observed revision: `18afa45c4ca6dc8aaf6dacaca7559fc5c290cb48` on `main`; installed HEAD matched. Local revision date: 2026-12-10T11:20:06Z refactor(compat)!: drop support for Neovim 0.11.
- Source configuration: `lua/randall/plugins/gitsigns.lua`.
- Declared dependencies: none. Declared consumers: none.
- Loading/build/version declarations: event=['BufReadPre', 'BufNewFile'].
- Explicit keys in associated source: `<leader>hB`, `<leader>hD`, `<leader>hR`, `<leader>hS`, `<leader>hb`, `<leader>hd`, `<leader>hp`, `<leader>hr`, `<leader>hs`, `<leader>hu`, `[h`, `]h`, `ih`.
- External requirements: git.
- Maintenance checked 2026-12-14: Not archived; maintenance assurance unknown. Most recent repository push 2026-12-14; default branch `main`. [Repository](https://github.com/lewis6991/gitsigns.nvim); [metadata](https://api.github.com/repos/lewis6991/gitsigns.nvim); [pinned README](https://github.com/lewis6991/gitsigns.nvim/blob/18afa45c4ca6dc8aaf6dacaca7559fc5c290cb48/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: Git CLI + diff buffers.
- Proposal: Keep; verify current hunk APIs and minimum version. Replacement cost: High: hunk staging/reset, textobject, blame.

## indent-blankline.nvim

Indent guides. Actual usage: **unknown**.

- Observed revision: `241f445e6b6e71880a5c535d450e36d9e85c9f61` on `master`; installed HEAD matched. Local revision date: 2026-12-02T21:31:39+09:00 fix: resolve highlight links when copying highlight groups.
- Source configuration: `lua/randall/plugins/indent-blankline.lua`.
- Declared dependencies: none. Declared consumers: none.
- Loading/build/version declarations: event=['BufReadPre', 'BufNewFile'].
- Explicit keys in associated source: none; see plugin defaults and consumer mappings.
- External requirements: None.
- Maintenance checked 2026-12-14: Not archived; maintenance assurance unknown. Most recent repository push 2026-12-02; default branch `master`. [Repository](https://github.com/lukas-reineke/indent-blankline.nvim); [metadata](https://api.github.com/repos/lukas-reineke/indent-blankline.nvim); [pinned README](https://github.com/lukas-reineke/indent-blankline.nvim/blob/241f445e6b6e71880a5c535d450e36d9e85c9f61/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: listchars shows whitespace, not equivalent guides.
- Proposal: Keep provisionally; visual preference decision. Replacement cost: Low: native differs visually; Snacks indent optional.

## lazy.nvim

Plugin install, lock, loading and builds. Actual usage: **unknown**.

- Observed revision: `306a05526ada86a7b30af95c5cc81ffba93fef97` on `main`; installed HEAD matched. Local revision date: 2025-12-17T11:32:42Z chore(build): auto-generate rockspec mappings.
- Source configuration: `lua/randall/lazy.lua`.
- Declared dependencies: none. Declared consumers: none.
- Loading/build/version declarations: Startup by default, or loaded through parent dependency; see parents below..
- Explicit keys in associated source: none; see plugin defaults and consumer mappings.
- External requirements: git; network for missing repositories.
- Maintenance checked 2026-12-14: Not archived; maintenance assurance unknown. Most recent repository push 2026-06-29; default branch `main`. [Repository](https://github.com/folke/lazy.nvim); [metadata](https://api.github.com/repos/folke/lazy.nvim); [pinned README](https://github.com/folke/lazy.nvim/blob/306a05526ada86a7b30af95c5cc81ffba93fef97/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: vim.pack.
- Proposal: Confirmed: keep with lazy=false; foundation manager installed. Replacement cost: Low for retention; preserve explicit dependencies and build handling.

## lazygit.nvim

Floating LazyGit launcher and file filters. Actual usage: **unknown**.

- Observed revision: `8557434b285217fd0e284da252638567cebb3240` on `main`; installed HEAD matched. Local revision date: 2026-11-19T23:15:40-05:00 Worktree-aware lazygit: sync cwd and buffers (#174).
- Source configuration: `lua/randall/plugins/lazygit.lua`.
- Declared dependencies: plenary.nvim. Declared consumers: none.
- Loading/build/version declarations: cmd=['LazyGit', 'LazyGitConfig', 'LazyGitCurrentFile', 'LazyGitFilter', 'LazyGitFilterCurrentFile']; keys=['<leader>lg'].
- Explicit keys in associated source: `<leader>lg`.
- External requirements: git, lazygit.
- Maintenance checked 2026-12-14: Not archived; maintenance assurance unknown. Most recent repository push 2026-11-20; default branch `main`. [Repository](https://github.com/kdheepak/lazygit.nvim); [metadata](https://api.github.com/repos/kdheepak/lazygit.nvim); [pinned README](https://github.com/kdheepak/lazygit.nvim/blob/8557434b285217fd0e284da252638567cebb3240/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: terminal running lazygit.
- Proposal: Trial small native terminal wrapper; retain if filters/worktree behavior matter. Replacement cost: Medium: cwd, focus, reload and exit handling.

## lspkind.nvim

Completion kind pictograms. Actual usage: **unknown**.

- Observed revision: `c7274c48137396526b59d86232eabcdc7fed8a32` on `master`; installed HEAD matched. Local revision date: 2026-01-29T13:31:49+01:00 Merge pull request #95 from DrKJeff16/patch/fixup.
- Source configuration: `lua/randall/plugins/nvim-cmp.lua`.
- Declared dependencies: none. Declared consumers: nvim-cmp.
- Loading/build/version declarations: Startup by default, or loaded through parent dependency; see parents below..
- Explicit keys in associated source: none; see plugin defaults and consumer mappings.
- External requirements: Nerd Font.
- Maintenance checked 2026-12-14: Not archived; maintenance assurance unknown. Most recent repository push 2026-01-29; default branch `master`. [Repository](https://github.com/onsails/lspkind.nvim); [metadata](https://api.github.com/repos/onsails/lspkind.nvim); [pinned README](https://github.com/onsails/lspkind.nvim/blob/c7274c48137396526b59d86232eabcdc7fed8a32/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: Plain LSP kind text.
- Proposal: Optional; keep during completion baseline. Replacement cost: Low: presentation only.

## lualine.nvim

Statusline, encoding and lazy update indicator. Actual usage: **unknown**.

- Observed revision: `221ce6b2d999187044529f49da6554a92f740a96` on `master`; installed HEAD matched. Local revision date: 2026-05-31T08:29:19+06:00 fix: re-deepcopy extension sections to avoid shared-ref mutation (#1507) (#1509).
- Source configuration: `lua/randall/plugins/lualine.lua`.
- Declared dependencies: nvim-web-devicons. Declared consumers: none.
- Loading/build/version declarations: Startup by default, or loaded through parent dependency; see parents below..
- Explicit keys in associated source: none; see plugin defaults and consumer mappings.
- External requirements: Nerd Font optional.
- Maintenance checked 2026-12-14: Not archived; maintenance assurance unknown. Most recent repository push 2026-05-31; default branch `master`. [Repository](https://github.com/nvim-lualine/lualine.nvim); [metadata](https://api.github.com/repos/nvim-lualine/lualine.nvim); [pinned README](https://github.com/nvim-lualine/lualine.nvim/blob/221ce6b2d999187044529f49da6554a92f740a96/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: statusline expression.
- Proposal: Keep initially; decouple lazy.status if manager changes. Replacement cost: Medium: status rendering and redraw correctness.

## mason-lspconfig.nvim

Map Mason packages to LSP configs and enable servers. Actual usage: **unknown**.

- Observed revision: `761d376b5fbe6b21f659432ffadc1205c660176c` on `main`; installed HEAD matched. Local revision date: 2026-11-19T10:09:41Z chore: update generated code (#716).
- Source configuration: `lua/randall/plugins/lsp/mason.lua`.
- Declared dependencies: mason.nvim, nvim-jdtls, nvim-lspconfig. Declared consumers: none.
- Loading/build/version declarations: Startup by default, or loaded through parent dependency; see parents below..
- Explicit keys in associated source: none; see plugin defaults and consumer mappings.
- External requirements: Language-server runtimes; Mason requirements.
- Maintenance checked 2026-12-14: Not archived; maintenance assurance unknown. Most recent repository push 2026-12-14; default branch `main`. [Repository](https://github.com/mason-org/mason-lspconfig.nvim); [metadata](https://api.github.com/repos/mason-org/mason-lspconfig.nvim); [pinned README](https://github.com/mason-org/mason-lspconfig.nvim/blob/761d376b5fbe6b21f659432ffadc1205c660176c/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: vim.lsp.enable plus explicit package setup.
- Proposal: Keep with Mason if desired; replace bulk enable list with explicit languages. Replacement cost: Medium: installation/activation separation.

## mason-tool-installer.nvim

Automatic formatter/linter provisioning. Actual usage: **unknown**.

- Observed revision: `443f1ef8b5e6bf47045cb2217b6f748a223cf7dc` on `main`; installed HEAD matched. Local revision date: 2026-01-22T14:52:23-06:00 Merge pull request #85 from zachbugay/main.
- Source configuration: `lua/randall/plugins/lsp/mason.lua`.
- Declared dependencies: mason.nvim. Declared consumers: none.
- Loading/build/version declarations: Startup by default, or loaded through parent dependency; see parents below..
- Explicit keys in associated source: none; see plugin defaults and consumer mappings.
- External requirements: npm/pip/Go/etc according to chosen tools.
- Maintenance checked 2026-12-14: Not archived; maintenance assurance unknown. Most recent repository push 2026-01-22; default branch `main`. [Repository](https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim); [metadata](https://api.github.com/repos/WhoIsSethDaniel/mason-tool-installer.nvim); [pinned README](https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim/blob/443f1ef8b5e6bf47045cb2217b6f748a223cf7dc/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: Documented optional setup command.
- Proposal: Exclude from ordinary startup; decide optional installer later. Replacement cost: Low–medium: explicit reproducible package manifest.

## mason.nvim

Download and expose external developer tools. Actual usage: **unknown**.

- Observed revision: `2a6940af80375532e5e9e7c1f2fc6319a1b7a69d` on `main`; installed HEAD matched. Local revision date: 2026-06-11T16:14:45+02:00 chore(main): release 2.3.1 (#2099).
- Source configuration: `lua/randall/plugins/lsp/mason.lua`.
- Declared dependencies: none. Declared consumers: mason-lspconfig.nvim, mason-tool-installer.nvim.
- Loading/build/version declarations: Startup by default, or loaded through parent dependency; see parents below..
- Explicit keys in associated source: none; see plugin defaults and consumer mappings.
- External requirements: curl, tar/unzip and per-package runtimes/build tools.
- Maintenance checked 2026-12-14: Not archived; maintenance assurance unknown. Most recent repository push 2026-06-19; default branch `main`. [Repository](https://github.com/mason-org/mason.nvim); [metadata](https://api.github.com/repos/mason-org/mason.nvim); [pinned README](https://github.com/mason-org/mason.nvim/blob/2a6940af80375532e5e9e7c1f2fc6319a1b7a69d/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: System or project package managers.
- Proposal: Keep as optional tool installer, never mandatory startup. Replacement cost: Medium: portability, paths, versions, package availability.

## nerdy.nvim

Nerd Font glyph picker and Telescope extension. Actual usage: **unknown**.

- Observed revision: `313260b2dd2054b6fc7327fe70f3e0aa06aa7cb8` on `main`; installed HEAD matched. Local revision date: 2026-10-02T07:56:36Z docs: update help docs.
- Source configuration: `lua/randall/plugins/nerdy-nvim.lua`.
- Declared dependencies: dressing.nvim, telescope.nvim. Declared consumers: none.
- Loading/build/version declarations: cmd=Nerdy.
- Explicit keys in associated source: none; see plugin defaults and consumer mappings.
- External requirements: Nerd Font.
- Maintenance checked 2026-12-14: Not archived; maintenance assurance unknown. Most recent repository push 2026-10-02; default branch `main`. [Repository](https://github.com/2KAbhishek/nerdy.nvim); [metadata](https://api.github.com/repos/2KAbhishek/nerdy.nvim); [pinned README](https://github.com/2KAbhishek/nerdy.nvim/blob/313260b2dd2054b6fc7327fe70f3e0aa06aa7cb8/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: Glyph reference text / digraphs not equivalent.
- Proposal: Optional; retain if glyph picker used, repair dependency order. Replacement cost: Low–medium: picker replacement and font support.

## nvim-autopairs

Automatic delimiters, Tree-sitter checks and cmp confirmation hook. Actual usage: **unknown**.

- Observed revision: `3172f40c16563db871a58f20d205c710ad782311` on `master`; installed HEAD matched. Local revision date: 2026-10-10T21:09:53+07:00 chore: delete index on test name.
- Source configuration: `lua/randall/plugins/autopairs.lua`.
- Declared dependencies: nvim-cmp. Declared consumers: none.
- Loading/build/version declarations: event=['InsertEnter'].
- Explicit keys in associated source: none; see plugin defaults and consumer mappings.
- External requirements: Parsers for check_ts.
- Maintenance checked 2026-12-14: Not archived; maintenance assurance unknown. Most recent repository push 2026-10-10; default branch `master`. [Repository](https://github.com/windwp/nvim-autopairs); [metadata](https://api.github.com/repos/windwp/nvim-autopairs); [pinned README](https://github.com/windwp/nvim-autopairs/blob/3172f40c16563db871a58f20d205c710ad782311/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: Insert mappings / manual delimiters.
- Proposal: Keep; explicitly test CR interaction with completion. Replacement cost: Medium: undo, quotes, parser checks, completion integration.

## nvim-cmp

LSP, snippets, path and buffer completion menu. Actual usage: **unknown**.

- Observed revision: `fe29aba4117227a6df637bc41e4b4fb4e98864a0` on `main`; installed HEAD matched. Local revision date: 2026-11-05T19:06:21+09:00 perf(char): use lookup tables in match and is_semantic_index (#2246).
- Source configuration: `lua/randall/plugins/autopairs.lua`, `lua/randall/plugins/nvim-cmp.lua`.
- Declared dependencies: LuaSnip, cmp-buffer, cmp-nvim-lsp, cmp-path, cmp_luasnip, friendly-snippets, lspkind.nvim. Declared consumers: nvim-autopairs.
- Loading/build/version declarations: event=InsertEnter.
- Explicit keys in associated source: none; see plugin defaults and consumer mappings.
- External requirements: LSP servers; optional snippet build tools.
- Maintenance checked 2026-12-14: Not archived; maintenance assurance unknown. Most recent repository push 2026-11-05; default branch `main`. [Repository](https://github.com/hrsh7th/nvim-cmp); [metadata](https://api.github.com/repos/hrsh7th/nvim-cmp); [pinned README](https://github.com/hrsh7th/nvim-cmp/blob/fe29aba4117227a6df637bc41e4b4fb4e98864a0/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: vim.lsp.completion + built-in completion.
- Proposal: Keep first; compare native and stable Blink in focused trial. Replacement cost: High: insert keys, menu selection, sources and snippets.

## nvim-jdtls

Java LSP extensions and workspace handling. Actual usage: **unknown**.

- Observed revision: `6e9d953f0b82bccdb834cfde0e893f3119c22592` on `master`; installed HEAD matched. Local revision date: 2026-05-20T13:58:02+02:00 Use buf from BufReadCmd to open classfiles.
- Source configuration: `lua/randall/plugins/lsp/mason.lua`.
- Declared dependencies: none. Declared consumers: mason-lspconfig.nvim.
- Loading/build/version declarations: Startup by default, or loaded through parent dependency; see parents below..
- Explicit keys in associated source: none; see plugin defaults and consumer mappings.
- External requirements: jdtls, supported JDK; optional debug/test bundles.
- Maintenance checked 2026-12-14: Not archived; maintenance assurance unknown. Most recent repository push 2026-05-20; default branch `master`. [Repository](https://github.com/mfussenegger/nvim-jdtls); [metadata](https://api.github.com/repos/mfussenegger/nvim-jdtls); [pinned README](https://github.com/mfussenegger/nvim-jdtls/blob/6e9d953f0b82bccdb834cfde0e893f3119c22592/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: vim.lsp.start for basic JDTLS.
- Proposal: Defer until Java priority confirmed; fix broken setup if retained. Replacement cost: High: JDKs, project roots, workspace directories, optional debug.

## nvim-lint

Asynchronous external lint diagnostics. Actual usage: **unknown**.

- Observed revision: `232133d6aac0863e839abd81260c37da4c03f051` on `master`; installed HEAD matched. Local revision date: 2026-12-13T10:30:15+01:00 Fix URI absolute path handling in SARIF output (#28).
- Source configuration: `lua/randall/plugins/linting.lua`.
- Declared dependencies: none. Declared consumers: none.
- Loading/build/version declarations: event=['BufReadPre', 'BufNewFile'].
- Explicit keys in associated source: `<leader>l`.
- External requirements: eslint_d, pylint, shellcheck, tflint.
- Maintenance checked 2026-12-14: Not archived; maintenance assurance unknown. Most recent repository push 2026-12-13; default branch `master`. [Repository](https://github.com/mfussenegger/nvim-lint); [metadata](https://api.github.com/repos/mfussenegger/nvim-lint); [pinned README](https://github.com/mfussenegger/nvim-lint/blob/232133d6aac0863e839abd81260c37da4c03f051/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: makeprg/errorformat + quickfix; LSP diagnostics.
- Proposal: Keep only for nonduplicated CLI diagnostics; fix sh mapping. Replacement cost: Medium: tool policy, triggers, debounce, namespaces.

## nvim-lspconfig

Maintained language-server definitions. Actual usage: **unknown**.

- Observed revision: `6b6f65de414c5e5962ce4f68e2a73bb4affcf334` on `master`; installed HEAD matched. Local revision date: 2026-12-13T13:43:21Z docs: update configs.md skip-checks: true.
- Source configuration: `lua/randall/plugins/lsp/mason.lua`.
- Declared dependencies: none. Declared consumers: mason-lspconfig.nvim.
- Loading/build/version declarations: Startup by default, or loaded through parent dependency; see parents below..
- Explicit keys in associated source: none; see plugin defaults and consumer mappings.
- External requirements: Configured LSP servers and their runtimes.
- Maintenance checked 2026-12-14: Not archived; maintenance assurance unknown. Most recent repository push 2026-12-14; default branch `master`. [Repository](https://github.com/neovim/nvim-lspconfig); [metadata](https://api.github.com/repos/neovim/nvim-lspconfig); [pinned README](https://github.com/neovim/nvim-lspconfig/blob/6b6f65de414c5e5962ce4f68e2a73bb4affcf334/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: vim.lsp.config/enable APIs.
- Proposal: Keep definitions with native APIs; no legacy setup loop. Replacement cost: High if replacing definitions manually.

## nvim-surround

Add/delete/change surrounding delimiters. Actual usage: **unknown**.

- Observed revision: `2e93e154de9ff326def6480a4358bfc149d5da2c` on `main`; installed HEAD matched. Local revision date: 2026-05-02T19:30:18-04:00 chore(main): release 4.0.5 (#444).
- Source configuration: `lua/randall/plugins/surround.lua`.
- Declared dependencies: none. Declared consumers: none.
- Loading/build/version declarations: event=['BufReadPre', 'BufNewFile']; version=*.
- Explicit keys in associated source: none; see plugin defaults and consumer mappings.
- External requirements: None.
- Maintenance checked 2026-12-14: Not archived; maintenance assurance unknown. Most recent repository push 2026-06-08; default branch `main`. [Repository](https://github.com/kylechui/nvim-surround); [metadata](https://api.github.com/repos/kylechui/nvim-surround); [pinned README](https://github.com/kylechui/nvim-surround/blob/2e93e154de9ff326def6480a4358bfc149d5da2c/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: Manual operators and textobjects.
- Proposal: Keep. Replacement cost: Medium: ys/ds/cs, repeat and visual behavior.

## nvim-tree.lua

File tree and Git decorations. Actual usage: **unknown**.

- Observed revision: `61f0f36f1bca2447b5c96b7e147c20ad5aa53a70` on `master`; installed HEAD matched. Local revision date: 2026-12-14T13:33:13+11:00 chore(#3415): install zig for nightly Nvim builds (#3416).
- Source configuration: `lua/randall/plugins/nvim-tree.lua`.
- Declared dependencies: nvim-web-devicons. Declared consumers: none.
- Loading/build/version declarations: Startup by default, or loaded through parent dependency; see parents below..
- Explicit keys in associated source: `<leader>ec`, `<leader>ee`, `<leader>ef`, `<leader>er`.
- External requirements: git for Git integration; Nerd Font optional.
- Maintenance checked 2026-12-14: Not archived; maintenance assurance unknown. Most recent repository push 2026-12-14; default branch `master`. [Repository](https://github.com/nvim-tree/nvim-tree.lua); [metadata](https://api.github.com/repos/nvim-tree/nvim-tree.lua); [pinned README](https://github.com/nvim-tree/nvim-tree.lua/blob/61f0f36f1bca2447b5c96b7e147c20ad5aa53a70/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: netrw.
- Proposal: Keep first; netrw trial only if desired. Replacement cost: Medium–high: tree-local keys, operations, cwd semantics.

## nvim-treesitter

Legacy parser installer, queries, highlights and selection. Actual usage: **unknown**.

- Observed revision: `cf12346a3414fa1b06af75c79faebe7f76df080a` on `master`; installed HEAD matched. Local revision date: 2026-03-23T19:42:18+01:00 docs(readme): list support upper bounds.
- Source configuration: `lua/randall/plugins/treesitter.lua`.
- Declared dependencies: none. Declared consumers: none.
- Loading/build/version declarations: event=['BufReadPre', 'BufNewFile']; build=:TSUpdate.
- Explicit keys in associated source: none; see plugin defaults and consumer mappings.
- External requirements: Current main: tree-sitter CLI >=0.26.1, C compiler, curl, tar.
- Maintenance checked 2026-12-14: Locked master branch frozen; main developed separately. Most recent repository push 2026-12-12; default branch `main`. [Repository](https://github.com/nvim-treesitter/nvim-treesitter); [metadata](https://api.github.com/repos/nvim-treesitter/nvim-treesitter); [pinned README](https://github.com/nvim-treesitter/nvim-treesitter/blob/cf12346a3414fa1b06af75c79faebe7f76df080a/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: vim.treesitter.start; core does not supply every parser.
- Proposal: Migrate to supported main API with textobjects; explicit parser setup. Replacement cost: High: incompatible rewrite, parsers/queries/version matrix.

## nvim-treesitter-textobjects

Syntax selections, swaps, motions and repeat. Actual usage: **unknown**.

- Observed revision: `5ca4aaa6efdcc59be46b95a3e876300cfead05ef` on `master`; installed HEAD matched. Local revision date: 2025-10-31T11:55:44+09:00 docs: master is frozen.
- Source configuration: `lua/randall/plugins/nvim-treesitter-text-objects.lua`.
- Declared dependencies: none. Declared consumers: none.
- Loading/build/version declarations: lazy=True.
- Explicit keys in associated source: `,`, `;`, `F`, `T`, `f`, `t`.
- External requirements: Matching Tree-sitter queries and parsers.
- Maintenance checked 2026-12-14: Locked master branch frozen; main developed separately. Most recent repository push 2026-09-03; default branch `main`. [Repository](https://github.com/nvim-treesitter/nvim-treesitter-textobjects); [metadata](https://api.github.com/repos/nvim-treesitter/nvim-treesitter-textobjects); [pinned README](https://github.com/nvim-treesitter/nvim-treesitter-textobjects/blob/5ca4aaa6efdcc59be46b95a3e876300cfead05ef/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: Native textobjects cover only some syntax structures.
- Proposal: Migrate with Tree-sitter; repair missing load path and module typo. Replacement cost: High: full key parity and query coverage.

## nvim-ts-autotag

Auto-close and rename HTML-like tags. Actual usage: **unknown**.

- Observed revision: `dbecc3dacf47cfb6a68c444fc2243034986a61ee` on `main`; installed HEAD matched. Local revision date: 2026-12-13T17:25:35-06:00 fix: re-attach when the buffer filetype changes (#269).
- Source configuration: `lua/randall/plugins/nvim-ts-autotag.lua`.
- Declared dependencies: none. Declared consumers: none.
- Loading/build/version declarations: Startup by default, or loaded through parent dependency; see parents below..
- Explicit keys in associated source: none; see plugin defaults and consumer mappings.
- External requirements: Relevant parsers.
- Maintenance checked 2026-12-14: Not archived; maintenance assurance unknown. Most recent repository push 2026-12-13; default branch `main`. [Repository](https://github.com/windwp/nvim-ts-autotag); [metadata](https://api.github.com/repos/windwp/nvim-ts-autotag); [pinned README](https://github.com/windwp/nvim-ts-autotag/blob/dbecc3dacf47cfb6a68c444fc2243034986a61ee/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: Manual tag editing.
- Proposal: Optional for web workflows; keep if used. Replacement cost: Medium: embedded languages and parser compatibility.

## nvim-ts-context-commentstring

Comment syntax for embedded languages. Actual usage: **unknown**.

- Observed revision: `6141a40173c6efa98242dc951ed4b6f892c97027` on `main`; installed HEAD matched. Local revision date: 2026-04-04T20:54:42+03:00 docs: add comment about Neovim < 0.12 backwards compatibility.
- Source configuration: `lua/randall/plugins/comment.lua`.
- Declared dependencies: none. Declared consumers: Comment.nvim.
- Loading/build/version declarations: Startup by default, or loaded through parent dependency; see parents below..
- Explicit keys in associated source: none; see plugin defaults and consumer mappings.
- External requirements: Relevant parsers; not necessarily Tree-sitter installer plugin.
- Maintenance checked 2026-12-14: Not archived; maintenance assurance unknown. Most recent repository push 2026-04-04; default branch `main`. [Repository](https://github.com/JoosepAlviste/nvim-ts-context-commentstring); [metadata](https://api.github.com/repos/JoosepAlviste/nvim-ts-context-commentstring); [pinned README](https://github.com/JoosepAlviste/nvim-ts-context-commentstring/blob/6141a40173c6efa98242dc951ed4b6f892c97027/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: Native commenting plus context integration.
- Proposal: Keep only where embedded-language tests need it. Replacement cost: Medium: context selection must match parser injections.

## nvim-web-devicons

Filetype icons for tree, picker, tabs and status. Actual usage: **unknown**.

- Observed revision: `f7a6f1276208888ccea56ffb0f28cf4262b6b3ba` on `master`; installed HEAD matched. Local revision date: 2026-12-14T10:11:11+11:00 feat: add blyx icon (#663).
- Source configuration: `lua/randall/plugins/bufferline.lua`, `lua/randall/plugins/lualine.lua`, `lua/randall/plugins/nvim-tree.lua`, `lua/randall/plugins/telescope.lua`.
- Declared dependencies: none. Declared consumers: bufferline.nvim, lualine.nvim, nvim-tree.lua, telescope.nvim.
- Loading/build/version declarations: Startup by default, or loaded through parent dependency; see parents below..
- Explicit keys in associated source: `<leader>ec`, `<leader>ee`, `<leader>ef`, `<leader>er`, `<leader>fb`, `<leader>fc`, `<leader>ff`, `<leader>fh`, `<leader>fn`, `<leader>fr`, `<leader>fs`, `<leader>ft`.
- External requirements: Nerd Font for proper rendering.
- Maintenance checked 2026-12-14: Not archived; maintenance assurance unknown. Most recent repository push 2026-12-14; default branch `master`. [Repository](https://github.com/nvim-tree/nvim-web-devicons); [metadata](https://api.github.com/repos/nvim-tree/nvim-web-devicons); [pinned README](https://github.com/nvim-tree/nvim-web-devicons/blob/f7a6f1276208888ccea56ffb0f28cf4262b6b3ba/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: Plain text labels.
- Proposal: Keep while UI consumers remain. Replacement cost: Low: appearance and shared dependency.

## onedark.nvim

Dark theme with custom cursor/column highlights. Actual usage: **unknown**.

- Observed revision: `d2f3498662c69e5853a0a628160a979eba0b3d56` on `master`; installed HEAD matched. Local revision date: 2026-12-13T15:54:31+05:30 README: dark styles first, then their light versions.
- Source configuration: `lua/randall/plugins/colorscheme.lua`.
- Declared dependencies: none. Declared consumers: none.
- Loading/build/version declarations: priority=1000.
- Explicit keys in associated source: none; see plugin defaults and consumer mappings.
- External requirements: True-color terminal.
- Maintenance checked 2026-12-14: Not archived; maintenance assurance unknown. Most recent repository push 2026-12-14; default branch `master`. [Repository](https://github.com/navarasu/onedark.nvim); [metadata](https://api.github.com/repos/navarasu/onedark.nvim); [pinned README](https://github.com/navarasu/onedark.nvim/blob/d2f3498662c69e5853a0a628160a979eba0b3d56/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: Built-in colorschemes.
- Proposal: Keep familiar appearance first; validate obsolete options. Replacement cost: Low–medium: highlight names and UI integrations.

## plenary.nvim

Shared async/path/log utilities. Actual usage: **unknown**.

- Observed revision: `74b06c6c75e4eeb3108ec01852001636d85a932b` on `master`; installed HEAD matched. Local revision date: 2026-04-10T07:52:46+02:00 docs: provide info in readme that plenary will be archived in Q2 2026 (#677).
- Source configuration: `lua/randall/plugins/init.lua`, `lua/randall/plugins/lazygit.lua`, `lua/randall/plugins/telescope.lua`, `lua/randall/plugins/todo-comments.lua`.
- Declared dependencies: none. Declared consumers: lazygit.nvim, telescope.nvim, todo-comments.nvim.
- Loading/build/version declarations: Startup by default, or loaded through parent dependency; see parents below..
- Explicit keys in associated source: `<leader>fb`, `<leader>fc`, `<leader>ff`, `<leader>fh`, `<leader>fn`, `<leader>fr`, `<leader>fs`, `<leader>ft`, `<leader>lg`, `[t`, `]t`.
- External requirements: git/rg through consumers, not intrinsically all features.
- Maintenance checked 2026-12-14: Retired by maintainer notice; critical-fix window ended 2026-06-30. Most recent repository push 2026-04-10; default branch `master`. [Repository](https://github.com/nvim-lua/plenary.nvim); [metadata](https://api.github.com/repos/nvim-lua/plenary.nvim); [pinned README](https://github.com/nvim-lua/plenary.nvim/blob/74b06c6c75e4eeb3108ec01852001636d85a932b/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: vim.system, vim.fs, vim.uv and other core APIs.
- Proposal: Contain temporarily for pinned Telescope/todo; remove only after consumer migration. Replacement cost: High: transitive library; no global deprecated-helper shim.

## substitute.nvim

Register-based substitution operators. Actual usage: **unknown**.

- Observed revision: `0d2077398552f069abccbd964a26dd7cd26882cd` on `main`; installed HEAD matched. Local revision date: 2026-02-17T11:40:44+01:00 refactor: replace deprecated vim.highlight with vim.hl.
- Source configuration: `lua/randall/plugins/substitute.lua`.
- Declared dependencies: none. Declared consumers: none.
- Loading/build/version declarations: event=['BufReadPre', 'BufNewFile'].
- Explicit keys in associated source: `S`, `s`, `ss`.
- External requirements: None.
- Maintenance checked 2026-12-14: Not archived; maintenance assurance unknown. Most recent repository push 2026-02-17; default branch `main`. [Repository](https://github.com/gbprod/substitute.nvim); [metadata](https://api.github.com/repos/gbprod/substitute.nvim); [pinned README](https://github.com/gbprod/substitute.nvim/blob/0d2077398552f069abccbd964a26dd7cd26882cd/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: Visual put / editing operators.
- Proposal: Keep initially; user-facing s/S behavior differs from core. Replacement cost: Medium: register preservation, repeat and motion semantics.

## telescope-fzf-native.nvim

Compiled fuzzy sorting for Telescope. Actual usage: **unknown**.

- Observed revision: `b25b749b9db64d375d782094e2b9dce53ad53a40` on `main`; installed HEAD matched. Local revision date: 2026-05-06T16:30:31+02:00 fix: add shim for deprecated `vim.F.if_nil` (#159).
- Source configuration: `lua/randall/plugins/telescope.lua`.
- Declared dependencies: none. Declared consumers: telescope.nvim.
- Loading/build/version declarations: build=make.
- Explicit keys in associated source: `<leader>fb`, `<leader>fc`, `<leader>ff`, `<leader>fh`, `<leader>fn`, `<leader>fr`, `<leader>fs`, `<leader>ft`.
- External requirements: make + C compiler, or documented CMake route.
- Maintenance checked 2026-12-14: Not archived; maintenance assurance unknown. Most recent repository push 2026-05-06; default branch `main`. [Repository](https://github.com/nvim-telescope/telescope-fzf-native.nvim); [metadata](https://api.github.com/repos/nvim-telescope/telescope-fzf-native.nvim); [pinned README](https://github.com/nvim-telescope/telescope-fzf-native.nvim/blob/b25b749b9db64d375d782094e2b9dce53ad53a40/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: Telescope Lua sorter; vim.fn.matchfuzzy is not a drop-in.
- Proposal: Keep optional with checked build and graceful fallback. Replacement cost: Low–medium: build validation and platform toolchain.

## telescope.nvim

File/text/help/buffer/LSP/glyph pickers. Actual usage: **unknown**.

- Observed revision: `1e1bab730218eaf97fce743be3f56e51075928ac` on `master`; installed HEAD matched. Local revision date: 2026-11-08T12:47:43+01:00 fix(previewers): don't run file names through the shell in the mime check.
- Source configuration: `lua/randall/plugins/nerdy-nvim.lua`, `lua/randall/plugins/telescope.lua`.
- Declared dependencies: nvim-web-devicons, plenary.nvim, telescope-fzf-native.nvim, todo-comments.nvim. Declared consumers: nerdy.nvim.
- Loading/build/version declarations: Startup by default, or loaded through parent dependency; see parents below..
- Explicit keys in associated source: `<leader>fb`, `<leader>fc`, `<leader>ff`, `<leader>fh`, `<leader>fn`, `<leader>fr`, `<leader>fs`, `<leader>ft`.
- External requirements: rg for live_grep; fd optional file finder; make/CC for optional fzf.
- Maintenance checked 2026-12-14: Not archived; maintenance assurance unknown. Most recent repository push 2026-12-10; default branch `master`. [Repository](https://github.com/nvim-telescope/telescope.nvim); [metadata](https://api.github.com/repos/nvim-telescope/telescope.nvim); [pinned README](https://github.com/nvim-telescope/telescope.nvim/blob/1e1bab730218eaf97fce743be3f56e51075928ac/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: find, grep, quickfix, native LSP navigation.
- Proposal: Keep initially if compatibility repair is small; evaluate newer branch separately. Replacement cost: High: many mappings, extension APIs, preview and Plenary coupling.

## todo-comments.nvim

Highlight and search TODO markers; next/previous TODO. Actual usage: **unknown**.

- Observed revision: `31e3c38ce9b29781e4422fc0322eb0a21f4e8668` on `main`; installed HEAD matched. Local revision date: 2025-11-10T09:55:22+01:00 chore(main): release 1.5.0 (#345).
- Source configuration: `lua/randall/plugins/telescope.lua`, `lua/randall/plugins/todo-comments.lua`.
- Declared dependencies: plenary.nvim. Declared consumers: telescope.nvim.
- Loading/build/version declarations: event=['BufReadPre', 'BufNewFile'].
- Explicit keys in associated source: `<leader>fb`, `<leader>fc`, `<leader>ff`, `<leader>fh`, `<leader>fn`, `<leader>fr`, `<leader>fs`, `<leader>ft`, `[t`, `]t`.
- External requirements: rg for project search.
- Maintenance checked 2026-12-14: Not archived; maintenance assurance unknown. Most recent repository push 2025-11-10; default branch `main`. [Repository](https://github.com/folke/todo-comments.nvim); [metadata](https://api.github.com/repos/folke/todo-comments.nvim); [pinned README](https://github.com/folke/todo-comments.nvim/blob/31e3c38ce9b29781e4422fc0322eb0a21f4e8668/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: Search/grep and quickfix.
- Proposal: Keep if TODO search useful; dependency ties to Plenary. Replacement cost: Medium: keyword semantics, highlighting, picker integration.

## trouble.nvim

Workspace diagnostics, symbols, LSP and list views. Actual usage: **unknown**.

- Observed revision: `2013559c707ee997a205b29fb21cdde058bb9ad7` on `main`; installed HEAD matched. Local revision date: 2026-12-08T12:03:57Z chore(build): auto-generated vimdocs.
- Source configuration: `lua/randall/plugins/trouble.lua`.
- Declared dependencies: none. Declared consumers: none.
- Loading/build/version declarations: cmd=Trouble; keys=['<leader>xx', '<leader>xX', '<leader>cs', '<leader>cl', '<leader>xL', '<leader>xQ'].
- Explicit keys in associated source: `<leader>cl`, `<leader>cs`, `<leader>xL`, `<leader>xQ`, `<leader>xX`, `<leader>xx`.
- External requirements: No required external tool beyond producers.
- Maintenance checked 2026-12-14: Not archived; maintenance assurance unknown. Most recent repository push 2026-12-08; default branch `main`. [Repository](https://github.com/folke/trouble.nvim); [metadata](https://api.github.com/repos/folke/trouble.nvim); [pinned README](https://github.com/folke/trouble.nvim/blob/2013559c707ee997a205b29fb21cdde058bb9ad7/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: Quickfix/location list / native diagnostics.
- Proposal: Keep first; demonstrate native alternatives before removal. Replacement cost: Medium: view filtering, preview and local actions.

## vim-fugitive

Git status, diff, merge and rebase workflow. Actual usage: **unknown**.

- Observed revision: `3b753cf8c6a4dcde6edee8827d464ba9b8c4a6f0` on `master`; installed HEAD matched. Local revision date: 2026-03-07T14:15:53-05:00 Use --list-cmds=others instead of hunting through PATH.
- Source configuration: `lua/randall/plugins/vim-fugitive.lua`.
- Declared dependencies: none. Declared consumers: none.
- Loading/build/version declarations: Startup by default, or loaded through parent dependency; see parents below..
- Explicit keys in associated source: `<leader>gd`, `<leader>gr`, `<leader>gs`, `<leader>gw`, `gdh`, `gdl`.
- External requirements: git.
- Maintenance checked 2026-12-14: Not archived; maintenance assurance unknown. Most recent repository push 2026-03-07; default branch `master`. [Repository](https://github.com/tpope/vim-fugitive); [metadata](https://api.github.com/repos/tpope/vim-fugitive); [pinned README](https://github.com/tpope/vim-fugitive/blob/3b753cf8c6a4dcde6edee8827d464ba9b8c4a6f0/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: Git CLI in terminal / diffget.
- Proposal: Keep; review destructive bindings and gd prefix collision. Replacement cost: High: preserve Git-buffer and merge behavior.

## vim-maximizer

Toggle maximized split and restore layout. Actual usage: **unknown**.

- Observed revision: `2e54952fe91e140a2e69f35f22131219fcd9c5f1` on `master`; installed HEAD matched. Local revision date: 2015-08-22T00:37:25+02:00 Merge pull request #3 from 907th/master.
- Source configuration: `lua/randall/plugins/vim-maximizer.lua`.
- Declared dependencies: none. Declared consumers: none.
- Loading/build/version declarations: keys=['<leader>sm'].
- Explicit keys in associated source: `<leader>sm`.
- External requirements: None.
- Maintenance checked 2026-12-14: Not archived; maintenance assurance unknown. Most recent repository push 2022-03-10; default branch `master`. [Repository](https://github.com/szw/vim-maximizer); [metadata](https://api.github.com/repos/szw/vim-maximizer); [pinned README](https://github.com/szw/vim-maximizer/blob/2e54952fe91e140a2e69f35f22131219fcd9c5f1/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: wincmd plus winrestcmd.
- Proposal: Trial small native implementation or keep stable plugin. Replacement cost: Medium: nested layouts, closed windows and restoration.

## vim-tmux-navigator

Navigate Neovim splits and tmux panes. Actual usage: **unknown**.

- Observed revision: `fb217852efb294a50a10507fc8d53709696b6e23` on `master`; installed HEAD matched. Local revision date: 2026-11-17T20:38:06-05:00 Shell-escape tmux socket path in TmuxCommand.
- Source configuration: `lua/randall/plugins/init.lua`.
- Declared dependencies: none. Declared consumers: none.
- Loading/build/version declarations: Startup by default, or loaded through parent dependency; see parents below..
- Explicit keys in associated source: none; see plugin defaults and consumer mappings.
- External requirements: tmux for cross-pane behavior; works within Vim without it.
- Maintenance checked 2026-12-14: Not archived; maintenance assurance unknown. Most recent repository push 2026-11-18; default branch `master`. [Repository](https://github.com/christoomey/vim-tmux-navigator); [metadata](https://api.github.com/repos/christoomey/vim-tmux-navigator); [pinned README](https://github.com/christoomey/vim-tmux-navigator/blob/fb217852efb294a50a10507fc8d53709696b6e23/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: wincmd for editor splits only.
- Proposal: Keep only if tmux integration matters; native fallback for splits. Replacement cost: Low without tmux, medium with tmux.

## which-key.nvim

Discover leader/operator mappings. Actual usage: **unknown**.

- Observed revision: `3aab2147e74890957785941f0c1ad87d0a44c15a` on `main`; installed HEAD matched. Local revision date: 2025-10-28T15:15:28Z chore(build): auto-generated vimdocs.
- Source configuration: `lua/randall/plugins/which-key.lua`.
- Declared dependencies: none. Declared consumers: none.
- Loading/build/version declarations: event=VeryLazy.
- Explicit keys in associated source: none; see plugin defaults and consumer mappings.
- External requirements: None.
- Maintenance checked 2026-12-14: Not archived; maintenance assurance unknown. Most recent repository push 2025-10-28; default branch `main`. [Repository](https://github.com/folke/which-key.nvim); [metadata](https://api.github.com/repos/folke/which-key.nvim); [pinned README](https://github.com/folke/which-key.nvim/blob/3aab2147e74890957785941f0c1ad87d0a44c15a/README.md). Push dates can include non-default branches and do not prove fixes or release quality.
- Native alternative: Built-in mapping display / command help.
- Proposal: Keep; document prefix delays and conflicts. Replacement cost: Medium: discoverability and local context.
