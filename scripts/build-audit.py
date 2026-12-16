#!/usr/bin/env python3
"""Render the reviewed audit from collected declarations and upstream metadata."""
import collections
import json
from pathlib import Path
import re

REPO = Path(__file__).resolve().parents[1]
DOCS = REPO / "docs"
inventory = json.loads((DOCS / "plugin-inventory.json").read_text())
upstream = {r["plugin"]: r for r in json.loads((DOCS / "upstream-maintenance.json").read_text())}
evidence = json.loads((DOCS / "source-evidence.json").read_text())

# purpose | native option | proposed action | replacement cost | external requirements
REVIEW = """
Comment.nvim|Comment operators, block comments and embedded-language hook|Native gc/gcc; block and extra commands need parity checks|Trial native commenting; retain until block/embedded tests pass|Medium: gb/gbc/gco/gcO/gcA and mixed languages|Parsers for context hook
LuaSnip|Snippet engine used by cmp|vim.snippet|Retain with cmp; reassess after completion trial|Medium: snippet compatibility and expansion/jump behavior|make and C toolchain for optional jsregexp
alpha-nvim|Startup dashboard with familiar launch shortcuts|Empty buffer plus commands|Keep initially; optional by preference|Low: recreate six launch actions|None
auto-session|Save/restore sessions per working directory|mksession/source|Keep initially with candidate-only storage|Medium: exclusions, trust, cwd and restore lifecycle|None
bufferline.nvim|Tab-page display, configured in tabs mode|tabline / showtabline|Trial native tabline; preserve tab workflow|Low–medium: visual parity, fix deprecated helper if retained|Nerd Font for icons
cmp-buffer|Completion from buffer words|Built-in keyword completion|Keep with cmp; fold into alternative if chosen|Low in isolation; coupled to engine decision|None
cmp-nvim-lsp|Completion capability adapter and LSP source|vim.lsp.completion|Keep with cmp; explicitly configure capabilities|Medium: verify client capabilities, snippet support|Language-server executables
cmp-path|Filesystem path completion source|Built-in file completion|Keep with cmp|Low; preserve mixed-source menu behavior|None
cmp_luasnip|Bridge LuaSnip to cmp menu|vim.snippet plus native completion glue|Keep only while both consumers remain|Low; expansion selection and jumps need tests|None
conform.nvim|Formatter chaining and range/manual formatting|vim.lsp.buf.format / formatprg|Keep; preserve formatting on save as requested; repair Helm guard|High: chaining, project policy, CLI/LSP fallback|prettier, stylua, isort, black, shfmt; optional LSP formatters
doing.nvim|Task reminders and winbar|No equivalent task store; text buffer possible|Keep provisionally; ask about workflow and data|Medium: preserve task persistence and shortcuts|None
dressing.nvim|Floating input and selection UI|vim.ui.input/select defaults|Replace archived UI layer; trial native first, Snacks input if useful|Medium: selection UI and Nerdy integration|None
friendly-snippets|Community VS Code snippet collection|No equivalent collection in core|Keep if snippets are useful|Low: collection is separate from engine|None
gitsigns.nvim|Git signs, hunks, blame and diff actions|Git CLI + diff buffers|Keep; verify current hunk APIs and minimum version|High: hunk staging/reset, textobject, blame|git
indent-blankline.nvim|Indent guides|listchars shows whitespace, not equivalent guides|Keep provisionally; visual preference decision|Low: native differs visually; Snacks indent optional|None
lazy.nvim|Plugin install, lock, loading and builds|vim.pack|Confirmed: keep with lazy=false; foundation manager installed|Low for retention; preserve explicit dependencies and build handling|git; network for missing repositories
lazygit.nvim|Floating LazyGit launcher and file filters|terminal running lazygit|Trial small native terminal wrapper; retain if filters/worktree behavior matter|Medium: cwd, focus, reload and exit handling|git, lazygit
lspkind.nvim|Completion kind pictograms|Plain LSP kind text|Optional; keep during completion baseline|Low: presentation only|Nerd Font
lualine.nvim|Statusline, encoding and lazy update indicator|statusline expression|Keep initially; decouple lazy.status if manager changes|Medium: status rendering and redraw correctness|Nerd Font optional
mason-lspconfig.nvim|Map Mason packages to LSP configs and enable servers|vim.lsp.enable plus explicit package setup|Keep with Mason if desired; replace bulk enable list with explicit languages|Medium: installation/activation separation|Language-server runtimes; Mason requirements
mason-tool-installer.nvim|Automatic formatter/linter provisioning|Documented optional setup command|Exclude from ordinary startup; decide optional installer later|Low–medium: explicit reproducible package manifest|npm/pip/Go/etc according to chosen tools
mason.nvim|Download and expose external developer tools|System or project package managers|Keep as optional tool installer, never mandatory startup|Medium: portability, paths, versions, package availability|curl, tar/unzip and per-package runtimes/build tools
nerdy.nvim|Nerd Font glyph picker and Telescope extension|Glyph reference text / digraphs not equivalent|Optional; retain if glyph picker used, repair dependency order|Low–medium: picker replacement and font support|Nerd Font
nvim-autopairs|Automatic delimiters, Tree-sitter checks and cmp confirmation hook|Insert mappings / manual delimiters|Keep; explicitly test CR interaction with completion|Medium: undo, quotes, parser checks, completion integration|Parsers for check_ts
nvim-cmp|LSP, snippets, path and buffer completion menu|vim.lsp.completion + built-in completion|Keep first; compare native and stable Blink in focused trial|High: insert keys, menu selection, sources and snippets|LSP servers; optional snippet build tools
nvim-jdtls|Java LSP extensions and workspace handling|vim.lsp.start for basic JDTLS|Defer until Java priority confirmed; fix broken setup if retained|High: JDKs, project roots, workspace directories, optional debug|jdtls, supported JDK; optional debug/test bundles
nvim-lint|Asynchronous external lint diagnostics|makeprg/errorformat + quickfix; LSP diagnostics|Keep only for nonduplicated CLI diagnostics; fix sh mapping|Medium: tool policy, triggers, debounce, namespaces|eslint_d, pylint, shellcheck, tflint
nvim-lspconfig|Maintained language-server definitions|vim.lsp.config/enable APIs|Keep definitions with native APIs; no legacy setup loop|High if replacing definitions manually|Configured LSP servers and their runtimes
nvim-surround|Add/delete/change surrounding delimiters|Manual operators and textobjects|Keep|Medium: ys/ds/cs, repeat and visual behavior|None
nvim-tree.lua|File tree and Git decorations|netrw|Keep first; netrw trial only if desired|Medium–high: tree-local keys, operations, cwd semantics|git for Git integration; Nerd Font optional
nvim-treesitter|Legacy parser installer, queries, highlights and selection|vim.treesitter.start; core does not supply every parser|Migrate to supported main API with textobjects; explicit parser setup|High: incompatible rewrite, parsers/queries/version matrix|Current main: tree-sitter CLI >=0.26.1, C compiler, curl, tar
nvim-treesitter-textobjects|Syntax selections, swaps, motions and repeat|Native textobjects cover only some syntax structures|Migrate with Tree-sitter; repair missing load path and module typo|High: full key parity and query coverage|Matching Tree-sitter queries and parsers
nvim-ts-autotag|Auto-close and rename HTML-like tags|Manual tag editing|Optional for web workflows; keep if used|Medium: embedded languages and parser compatibility|Relevant parsers
nvim-ts-context-commentstring|Comment syntax for embedded languages|Native commenting plus context integration|Keep only where embedded-language tests need it|Medium: context selection must match parser injections|Relevant parsers; not necessarily Tree-sitter installer plugin
nvim-web-devicons|Filetype icons for tree, picker, tabs and status|Plain text labels|Keep while UI consumers remain|Low: appearance and shared dependency|Nerd Font for proper rendering
onedark.nvim|Dark theme with custom cursor/column highlights|Built-in colorschemes|Keep familiar appearance first; validate obsolete options|Low–medium: highlight names and UI integrations|True-color terminal
plenary.nvim|Shared async/path/log utilities|vim.system, vim.fs, vim.uv and other core APIs|Contain temporarily for pinned Telescope/todo; remove only after consumer migration|High: transitive library; no global deprecated-helper shim|git/rg through consumers, not intrinsically all features
substitute.nvim|Register-based substitution operators|Visual put / editing operators|Keep initially; user-facing s/S behavior differs from core|Medium: register preservation, repeat and motion semantics|None
telescope-fzf-native.nvim|Compiled fuzzy sorting for Telescope|Telescope Lua sorter; vim.fn.matchfuzzy is not a drop-in|Keep optional with checked build and graceful fallback|Low–medium: build validation and platform toolchain|make + C compiler, or documented CMake route
telescope.nvim|File/text/help/buffer/LSP/glyph pickers|find, grep, quickfix, native LSP navigation|Keep initially if compatibility repair is small; evaluate newer branch separately|High: many mappings, extension APIs, preview and Plenary coupling|rg for live_grep; fd optional file finder; make/CC for optional fzf
todo-comments.nvim|Highlight and search TODO markers; next/previous TODO|Search/grep and quickfix|Keep if TODO search useful; dependency ties to Plenary|Medium: keyword semantics, highlighting, picker integration|rg for project search
trouble.nvim|Workspace diagnostics, symbols, LSP and list views|Quickfix/location list / native diagnostics|Keep first; demonstrate native alternatives before removal|Medium: view filtering, preview and local actions|No required external tool beyond producers
vim-fugitive|Git status, diff, merge and rebase workflow|Git CLI in terminal / diffget|Keep; review destructive bindings and gd prefix collision|High: preserve Git-buffer and merge behavior|git
vim-maximizer|Toggle maximized split and restore layout|wincmd plus winrestcmd|Trial small native implementation or keep stable plugin|Medium: nested layouts, closed windows and restoration|None
vim-tmux-navigator|Navigate Neovim splits and tmux panes|wincmd for editor splits only|Keep only if tmux integration matters; native fallback for splits|Low without tmux, medium with tmux|tmux for cross-pane behavior; works within Vim without it
which-key.nvim|Discover leader/operator mappings|Built-in mapping display / command help|Keep; document prefix delays and conflicts|Medium: discoverability and local context|None
"""
review = {}
for line in REVIEW.strip().splitlines():
    name, *fields = line.split("|")
    assert len(fields) == 5, name
    review[name] = fields
assert set(review) == {r["plugin"] for r in inventory}


def name_of(spec):
    return spec[0] if isinstance(spec, list) else spec["1"]


def esc(value):
    return str(value).replace("|", "\\|").replace("\n", "<br>")


def table(headers, rows):
    return "| " + " | ".join(headers) + " |\n|" + "|".join("---" for _ in headers) + "|\n" + "\n".join(
        "| " + " | ".join(esc(c) for c in row) + " |" for row in rows) + "\n"


def anchor(name):
    return re.sub(r"[^a-z0-9-]", "", name.lower())


specs = collections.defaultdict(list)
deps = collections.defaultdict(set)
parents = collections.defaultdict(set)
for decl in evidence["specs"]:
    name = name_of(decl["spec"]).split("/")[-1]
    specs[name].append(decl)
    if decl.get("parent"):
        parent = decl["parent"].split("/")[-1]
        deps[parent].add(name)
        parents[name].add(parent)

maintenance_rows, main_rows, details = [], [], []
for item in inventory:
    name = item["plugin"]
    purpose, native, action, cost, tools = review[name]
    u = upstream[name]
    state = "Archived" if u["archived"] else "Not archived; maintenance assurance unknown"
    if name == "plenary.nvim": state = "Retired by maintainer notice; critical-fix window ended 2026-06-30"
    if name in ("nvim-treesitter", "nvim-treesitter-textobjects"):
        state = "Locked master branch frozen; main developed separately"
    last_push = u["pushed_at"][:10]
    maintenance_rows.append([name, state, last_push, u["default_branch"], f'[repository]({u["repository"]}) / [API]({u["source"]})'])
    main_rows.append([f'[{name}](#{anchor(name)})', purpose, native, action, cost])
    declarations = specs[name]
    files = sorted({d["source"] for d in declarations})
    if name == "lazy.nvim": files = ["lua/randall/lazy.lua"]
    triggers = []
    for d in declarations:
        spec = d["spec"]
        if not isinstance(spec, dict): continue
        for key in ("event", "cmd", "keys", "lazy", "build", "version", "priority"):
            if key in spec:
                value = spec[key]
                if key == "keys": value = [k.get("1") if isinstance(k, dict) else k[0] for k in value]
                triggers.append(f"{key}={value}")
    if not triggers: triggers = ["Startup by default, or loaded through parent dependency; see parents below."]
    map_rows = [m for m in evidence["maps"] if m["source"] in files]
    keys = sorted({m["lhs"] for m in map_rows})
    detail = f"## {name}\n\n{purpose}. Actual usage: **unknown**.\n\n"
    detail += f"- Observed revision: `{item['commit']}` on `{item['branch']}`; installed HEAD matched. Local revision date: {item['installed_commit']}.\n"
    detail += f"- Source configuration: " + ", ".join(f"`{f}`" for f in files) + ".\n"
    detail += f"- Declared dependencies: {', '.join(sorted(deps[name])) or 'none'}. Declared consumers: {', '.join(sorted(parents[name])) or 'none'}.\n"
    detail += f"- Loading/build/version declarations: " + "; ".join(triggers) + ".\n"
    detail += f"- Explicit keys in associated source: " + (", ".join(f"`{k}`" for k in keys) or "none; see plugin defaults and consumer mappings") + ".\n"
    detail += f"- External requirements: {tools}.\n"
    detail += f"- Maintenance checked 2026-12-14: {state}. Most recent repository push {last_push}; default branch `{u['default_branch']}`. [Repository]({u['repository']}); [metadata]({u['source']}); [pinned README]({u['repository']}/blob/{item['commit']}/README.md). Push dates can include non-default branches and do not prove fixes or release quality.\n"
    detail += f"- Native alternative: {native}.\n- Proposal: {action}. Replacement cost: {cost}.\n"
    details.append(detail)

intro = """# Plugin audit

Reviewed 14 December 2026 against all live Lua files, 46 locked checkouts, installed Neovim 0.13 help, upstream repository metadata and selected upstream migration notices. The disposition table records audit proposals and subsequently confirmed manager/formatting choices. Usage is unknown for every plugin. The [foundation](foundation.md) and [navigation/Git stage](navigation-git.md) now implement core editing, the explorer, pickers and Git workflows. [Completion/snippets and local source counts](completion.md) are also implemented. [Supported syntax and textobjects](syntax.md) are also implemented; the first [language/formatting stage](languages.md) implements Terraform, YAML/Helm, Bash and Ansible. Other language modules remain upcoming.

All 46 checkout HEADs matched the lockfile. A matching lock does not establish support for Neovim 0.13, clean worktrees, available external tools or matching parser binaries. The original source-path namespace appears only as evidence; new modules will use neutral names.

The earlier automatically selected README descriptions have been replaced by reviewed purposes and dependency edges. Source declarations were evaluated with inert module proxies, so configuration functions could be inspected without loading the live profile or provisioning tools. This captures intent, not proof that every declared binding is effective. [Structured source evidence](source-evidence.json), [full pins](plugin-inventory.json), [maintenance metadata](upstream-maintenance.json), [keymap table](keybinding-audit.md), [tool audit](external-tools.md), and [manager experiments](plugin-manager-comparison.md) provide the evidence trail.

## Proposed disposition of all 46 plugins

Replacement costs are qualitative migration effort, not a judgment of plugin quality. A small plugin may preserve a valuable workflow; fewer plugins is not the objective.

"""
findings = """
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
"""
(DOCS / "plugin-audit.md").write_text(intro + table(["Plugin", "Purpose", "Native option", "Proposed action", "Replacement cost"], main_rows)
    + findings + "\n## Maintenance overview\n\nChecked 2026-12-14. API last-push is not a release date or compatibility guarantee.\n\n"
    + table(["Plugin", "State", "Last push", "Default branch", "Evidence"], maintenance_rows)
    + "\n## Per-plugin evidence\n\nDeclared edges below are normalized from dependency tables, not all implicit runtime consumers. Source-file key lists can include sibling/dependency declarations; the keymap report records exact contexts.\n\n"
    + "\n".join(details))

# Build a before/after table from explicit mappings and nested option mappings.
maps = list(evidence["maps"])
for setup in evidence["setups"]:
    if not setup["args"]: continue
    opts = setup["args"][0]
    if setup["module"] == "cmp.mapping.preset.insert":
        for lhs, rhs in opts.items():
            maps.append(dict(source=setup["source"], context="completion insert menu", mode="i", lhs=lhs, rhs=rhs, opts={}))
    if setup["module"] == "telescope.setup":
        for mode, items in opts.get("defaults", {}).get("mappings", {}).items():
            for lhs, rhs in items.items():
                maps.append(dict(source=setup["source"], context="Telescope picker override", mode=mode, lhs=lhs, rhs=rhs, opts={}))
    if setup["module"] == "nvim-treesitter.config.setup":
        for feature, config in opts.get("textobjects", {}).items():
            for category, values in config.items():
                if isinstance(values, dict):
                    for lhs, rhs in values.items():
                        desc = rhs.get("desc", rhs.get("query")) if isinstance(rhs, dict) else rhs
                        maps.append(dict(source=setup["source"], context=f"Tree-sitter {feature}/{category} (declared; broken setup)",
                                         mode="x,o" if feature == "select" else "n,x,o" if feature == "move" else "n", lhs=lhs, rhs=desc, opts={}))
    if setup["module"] == "nvim-treesitter.configs.setup":
        for action, lhs in opts.get("incremental_selection", {}).get("keymaps", {}).items():
            if lhs:
                maps.append(dict(source=setup["source"], context="Tree-sitter incremental selection", mode="n" if action == "init_selection" else "x",
                                 lhs=lhs, rhs=action, opts={}))

for plugin, values in evidence["defaults"].items():
    if plugin == "telescope.nvim":
        for mode, items in values.items():
            for lhs, rhs in items.items():
                maps.append(dict(source=f"{plugin}/lua/telescope/mappings.lua", context="Telescope picker default (overrides take precedence)",
                                 mode=mode, lhs=lhs, rhs=rhs, opts={}))
    if plugin == "Comment.nvim":
        for group in ("toggler", "opleader", "extra"):
            for action, lhs in values[group].items():
                maps.append(dict(source="Comment.nvim/lua/Comment/config.lua", context=f"Comment default/{group}", mode="n,x" if group == "opleader" else "n",
                                 lhs=lhs, rhs=action, opts={}))
    if plugin == "trouble.nvim":
        for lhs, rhs in values["keys"].items():
            desc = rhs.get("desc", rhs.get("action")) if isinstance(rhs, dict) else rhs
            mode = rhs.get("mode", "n") if isinstance(rhs, dict) else "n"
            maps.append(dict(source="trouble.nvim/lua/trouble/config/init.lua", context="Trouble view default", mode=mode,
                             lhs=lhs, rhs=desc, opts={}))
    if plugin == "dressing.nvim":
        for ui in ("input", "select"):
            for mode, items in values.get(ui, {}).get("mappings", {}).items():
                if isinstance(items, dict):
                    for lhs, rhs in items.items():
                        maps.append(dict(source="dressing.nvim/lua/dressing/config.lua", context=f"Dressing {ui} default", mode=mode, lhs=lhs, rhs=rhs, opts={}))
        for lhs, rhs in values.get("select", {}).get("builtin", {}).get("mappings", {}).items():
            maps.append(dict(source="dressing.nvim/lua/dressing/config.lua", context="Dressing builtin select backend", mode="n", lhs=lhs, rhs=rhs, opts={}))

# Defaults in Vimscript or simple plugin-specific contexts, inspected at pinned revisions.
for lhs, action in {"<C-h>":"left", "<C-j>":"down", "<C-k>":"up", "<C-l>":"right", "<C-\\>":"previous"}.items():
    maps.append(dict(source="vim-tmux-navigator/plugin/tmux_navigator.vim", context="default; terminal h/j/k/l only under tmux/FZF guard", mode="n", lhs=lhs, rhs=f"TmuxNavigate {action}", opts={}))
for lhs, action in {"<Down>":"next item, Select behavior", "<Up>":"previous item, Select behavior", "<C-n>":"next item or trigger completion", "<C-p>":"previous item or trigger completion", "<C-y>":"confirm select=false", "<C-e>":"abort override"}.items():
    maps.append(dict(source="nvim-cmp/lua/cmp/config/mapping.lua", context="cmp insert preset (overrides take precedence)", mode="i", lhs=lhs, rhs=action, opts={}))
for lhs, action in {"<CR>":"paired newline (completion also maps CR)", "<BS>":"paired backspace"}.items():
    maps.append(dict(source="nvim-autopairs/lua/nvim-autopairs.lua", context="autopairs insert defaults", mode="i", lhs=lhs, rhs=action, opts={}))
for lhs, action in {"e":"new file", "<leader>ee":"explorer", "<leader>ff":"find file", "<leader>fs":"find word", "<leader>wr":"restore session", "q":"quit"}.items():
    maps.append(dict(source="lua/randall/plugins/alpha.lua", context="Alpha dashboard button", mode="n", lhs=lhs, rhs=action, opts={}))
for lhs, action in {"<C-d>":"scroll down", "<C-u>":"scroll up"}.items():
    maps.append(dict(source="which-key.nvim/lua/which-key/config.lua", context="Which-key popup", mode="n", lhs=lhs, rhs=action, opts={}))
maps.append(dict(source="doing.nvim/lua/doing.lua:142", context="Doing editor", mode="n", lhs="q", rhs="close task editor", opts={}))

key_rows = []
for m in maps:
    if m["lhs"].startswith("<Plug>"): continue
    mode = ",".join(m["mode"]) if isinstance(m["mode"], list) else m["mode"]
    opts = m.get("opts", {})
    desc = (opts.get("desc") if isinstance(opts, dict) else None) or m.get("rhs", "<function>")
    if isinstance(desc, (dict, list)): desc = json.dumps(desc)
    after = "Preserve intent; implementation pending"
    if m["source"] == "lua/randall/core/keymaps.lua": after = "Implemented in core/keymaps.lua; tf now handles literal filenames safely"
    if m["source"] == "lua/randall/lsp.lua" and m["lhs"] in ("<leader>d", "[d", "]d"): after = "Implemented globally in core/diagnostics.lua for all diagnostic producers"
    if m["source"] in ("lua/randall/plugins/nvim-tree.lua", "lua/randall/plugins/telescope.lua", "lua/randall/plugins/todo-comments.lua"):
        after = "Restored in navigation stage with the same keys"
    if m["source"] in ("lua/randall/plugins/gitsigns.lua", "lua/randall/plugins/vim-fugitive.lua", "lua/randall/plugins/lazygit.lua"):
        after = "Restored in config/git.lua; LazyGit executable remains optional"
    if m["source"] == "lua/randall/plugins/nvim-cmp.lua" or m["source"].startswith("nvim-cmp/"):
        after = "Restored in config/completion.lua; added local snippet Tab/Shift-Tab jumps and source metrics"
    if m["source"].startswith("vim-tmux-navigator/"):
        after = "Restored through startup-loaded vim-tmux-navigator"
    if m["source"] == "lua/randall/lsp.lua" and m["lhs"] in ("gR", "gi", "gt", "<leader>D"):
        after = "Picker mapping restored; gR/gi/gt are local on LspAttach, Space-D is global"
    if m["source"] == "lua/randall/lsp.lua":
        after = "Restored with native LSP APIs; picker and diagnostic keys retained from earlier stages"
    if m["source"] == "lua/randall/plugins/formatting.lua":
        after = "Restored through shared Conform policy, with save/manual opt-outs and template guards"
    if m["source"] == "lua/randall/plugins/linting.lua":
        after = "Restored through the current language lint owner; missing tools explained"
    if "Tree-sitter" in m["context"] or m["source"] == "lua/randall/plugins/nvim-treesitter-text-objects.lua": after = "Restored with supported main APIs and native node selection; capture availability varies by language"
    if "Dressing" in m["context"]: after = "Compare replacement UI keys before removing Dressing"
    key_rows.append([mode, f'`{m["lhs"]}`', desc, m["context"], f'`{m["source"]}`' + (f':{m["line"]}' if m.get("line") else ""), after])
keyintro = """# Keybinding audit and preservation plan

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

"""
(DOCS / "keybinding-audit.md").write_text(keyintro + table(["Mode", "Before key", "Action", "Scope / status", "Source", "After proposal"], key_rows)
    + "\nCore Neovim's entire default keyspace is not repeated here. This table covers explicit live declarations and user-facing defaults in the configured editor/plugin interfaces. Dynamically contributed LSP server actions, snippet-defined keys and external LazyGit/tmux application bindings depend on runtime or external configuration and are not asserted as verified.\n")
(DOCS / "keybinding-inventory.json").write_text(json.dumps(maps, indent=2) + "\n")
print(f"Rendered {len(inventory)} reviewed plugins and {len(key_rows)} user-facing mapping declarations/defaults")
