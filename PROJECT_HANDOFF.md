# Dev environment handoff

14 December 2026 · Target first usable profile by Monday, 21 December

## Repository and launchers

The repository is [rshutt/dev-environment](https://github.com/rshutt/dev-environment).
Its local checkout is `~/.config/dev-environment`. The existing Git history
and branches carry forward from `rshutt/nvim-config`. Work on the repository
layout and terminal port is on `codex/dev-environment`, branched from the Java
reliability work with its in-progress edits carried forward.

- [Neovim development profile](nvim-dev/README.md) runs via `./nvim-dev/scripts/nvim-dev`.
- [Terminal configuration](terminal/README.md) runs via `./terminal/terminal-dev`
  for Zsh and `./terminal/terminal-dev tmux` for an isolated tmux session.
  WezTerm config is in `terminal/wezterm/wezterm.lua`.

## Terminal portability

The shared configuration carries the Mac's Zsh plugin preferences,
promptline snapshot, tmux bindings and OneDark status bar. The launcher keeps
history and the tmux socket under the root `.profile/terminal/`. Oh My Zsh
and TPM are optional. A user-provided tmuxline snapshot can override the
status bar. The old tmuxline source was commented out and no snapshot was
found during migration.

Zsh startup and tmux loading were smoke-tested on macOS. Pending verification
on Fedora WSL includes a first run from a fresh clone, WezTerm's default
domain, clipboard integration, prompt glyphs, and TPM installation.

## Neovim rebuild

Work in `~/.config/dev-environment/nvim-dev` for editor changes. Keep ~/.config/nvim and its data, caches, sessions and tools untouched. Miranda wants a custom Lua configuration she can understand and maintain. Preserve familiar workflows. The plugin/keymap audit and manager comparison are complete. Miranda confirmed the baseline choices and authorized the foundation, then explicitly requested the file explorer, Telescope and Git workflows. Those stages are implemented; see `docs/navigation-git.md` for the current scope and checks.

The Neovim paths in the historical notes below are relative to the inner `nvim-dev/` directory.

## Baseline and boundaries

- The live profile uses Homebrew Neovim 0.13.0 on Apple Silicon, WezTerm and zsh. Its configuration was outside Git. Its 46 locked plugin revisions matched the installed checkouts at audit time. This is a reference, not a rollback snapshot of the entire environment.
- Support macOS, Linux and WSL2. The employer’s OS and software permissions are unknown. Avoid hardcoded home paths, mandatory admin access and automatic bulk installs. Keep private machine settings out of Git.
- Launch every candidate with NVIM_APPNAME=nvim-dev. This separates standard profile paths but still uses the same Neovim binary and inherited PATH. Check absolute paths, symlinks and environment overrides before installing anything.

Run from the local project before changing files.

~~~sh
cd "$HOME/.config/dev-environment/nvim-dev" || exit 1
git status -sb
git log -1 --oneline
nvim --version | head -1
NVIM_APPNAME=nvim-dev nvim --headless -u NONE -i NONE \
  '+lua for _,k in ipairs({"config","data","state","cache"}) do print(k,vim.fn.stdpath(k)) end' +qa
~~~

## First work session

1. Read the live init.lua, lua/randall/core, lua/randall/lazy.lua, lua/randall/lsp.lua, lua/randall/plugins including lsp, after/lsp, ftplugin and lazy-lock.json. Inspect project instructions and any changes in the candidate.
2. Produce docs/plugin-audit.md with one row per locked plugin. Record purpose, configuration evidence, dependencies, triggers, mappings, external binaries, maintenance evidence with dates, native alternatives, proposed action and replacement cost. Identify overlooked dependencies and conflicting mappings. Mark actual usage unknown unless Miranda confirms it.
3. Compare lazy.nvim and vim.pack against the installed version’s help. Test restore from pinned revisions, bootstrapping, offline startup, lazy loading, native builds and rollback in disposable profiles. Completed comparison. Miranda initially selected vim.pack with simple loading, then reopened the decision after considering upgrade UI. Confirmed after reconsideration: lazy.nvim with simple startup loading. The minimal foundation is implemented; later stages remain.
4. Preserve keybindings in a before/after table. Build a minimal editor first, then navigation and Git, then completion and the prioritized language workflows. Keep each step independently testable.

## Findings to carry forward

Docker and JSON follow-up on `codex/neovim-docker-and-json` adds Dockerfile completion and diagnostics, Compose classification for the YAML workflow, and JSON/JSONC schema support and Prettier formatting. Dockerfile formatting remains deferred. Both servers were installed through Mason in the development profile. All 84 real language checks and eleven regression scenarios passed. The real checks include completion from a local JSON schema and preservation of JSONC comments.

Python/Go follow-up: codex/neovim-python-and-go branches from merged infrastructure main. Python keeps isort → Black, with Pyright type/navigation and Ruff lint/actions; project .venv selection is verified. Go uses gopls/goimports with go.work priority and no implicit SDK download. Six optional tools installed in the isolated profile, no plugin pin changes. Resolver skips stale interpreter launchers and Intel-only binaries on native arm64 macOS; existing nonworking Intel Go tools untouched. Python formatting has a 4s budget; shared formatter warnings no longer interrupt subsequent writes. Eleven combined scenarios, 41 Python/Go real checks and 61 infrastructure real checks passed; see docs/python-go.md. Other languages remain upcoming.

Language continuation (16 December): first language stage implemented on codex/neovim-lsp-and-formatting from syntax merge, 28 pinned plugins. Terraform/OpenTofu, YAML/Kubernetes, Helm, Bash and explicitly requested Ansible use native LSP configuration plus optional explicit Mason provisioning. Mason GUI retained; no mason-lspconfig bridge/automatic installs. Project → PATH → candidate Mason tool precedence. Ten tools freshly installed in candidate; runtime/cache paths stay within repo. Conform formats on save and Space-mp with shared opt-outs and Helm/Jinja guards; nvim-lint owns ShellCheck, TFLint and ansible-lint (duplicate server lint disabled). Fixed relative Ansible lint paths, TFLint coordinates, and literal ShellCheck filename behavior. LSP keys and bounded native restart restored. See docs/languages.md and language-{test-results,real-results,tool-versions}.json. Python/Go and other language modules remain future; real OpenTofu and Linux/WSL2 not tested. Install-validation helper exit bug fixed and success/failure/timeout tested; no test editor left open.

Syntax continuation (16 December): supported main Tree-sitter/textobjects implemented on codex/neovim-treesitter from status-bar merge, 24 locked plugins. Native highlighting and Neovim 0.13 node selection preserve Ctrl-Space/Backspace; existing select/swap/move/repeat keys restored. Fixed missing property query and scope capture, and preserved ]c/[c diff behavior for Fugitive. Ordinary indentation retained. Explicit TSSetup installs 19 priority parsers; no startup/build hook downloads. All 19 built inside candidate using checksum-verified CLI 0.27.3 in ignored .audit-work/tools (not on ordinary PATH), Apple clang 21. See docs/syntax.md, parser-build-results.json and syntax-test-results.json. Mason remains planned as optional explicit language-server installation, with native LSP activation/configuration. Language-server/format-on-save stage is next; Helm automatic filetype detection is deferred to it.

Status bar continuation (16 December): after completion PR #4 merged, created `codex/neovim-statusline` from clean updated main. Restored the existing lualine OneDark layout in `config/statusline.lua`, pinned the audited live revision, and retained devicons (22 packages total). No keybindings or top/tmux bars changed. Successful lualine setup disables core's fallback showmode indicator. Active/inactive rendering smoke passed without startup messages; see docs/statusline.md. Syntax and language/formatting remain next.

Completion continuation (16 December): nvim-cmp, LuaSnip/friendly-snippets and the four existing sources are restored, for 21 locked packages. Existing completion keys remain; Tab/Shift-Tab jump within active snippets in insert/select mode. Local source-only acceptance counts have CompletionStats/CompletionStatsReset commands. Optional regex builds are explicit via CompletionBuildRegex. See docs/completion.md and docs/completion-test-results.json. No real language server is enabled; syntax and language/formatting remain next. nvim-cmp emits an upstream stylize_markdown deprecation warning on documentation display; no shim was added.

Navigation/Git continuation: nvim-tree, Telescope (including TODO/glyph pickers), Gitsigns, Fugitive, lazygit.nvim and tmux navigation are restored with existing keys. Native sorter failure falls back to Lua. Nerdy uses Telescope directly; Dressing was not installed. Plenary remains a required pinned dependency with a recorded upstream if_nil health warning, without a global shim. The actual LazyGit executable is absent; its guarded launcher and isolated config/state environment were tested using a recording executable. Eleven integration scenarios and a terminal watcher/picker/status smoke check passed. Completion, supported syntax and language/formatting setup remain upcoming.

Continuation audit completed on 14 December 2026: see `docs/architecture-proposal.md`, `docs/plugin-audit.md`, `docs/keybinding-audit.md`, `docs/external-tools.md` and `docs/plugin-manager-comparison.md`. All 46 plugin HEADs still matched the lock; public maintenance metadata was checked for all 46. Manager fixtures, real pinned-plugin bootstrap/offline startup, actual startup loading, fzf build/fallback and targeted Helm/shell/yank checks are recorded in the reports. Miranda initially selected vim.pack, then reconsidered in favor of Lazy’s simpler upgrade management; the confirmed selection is lazy.nvim with simple startup loading. The minimal foundation is now implemented, with Lazy and OneDark initially. The navigation/Git stage now adds 11 audited packages (13 locked packages total). Interactive behavior, full language workflows and Linux/WSL2 remain untested. Existing live configuration hashes were unchanged after the checks.

- TextYankPost in lua/randall/core/autocmd.lua still calls vim.highlight.on_yank(). Use vim.hl.hl_op() on 0.13. Verify by yanking text before running :checkhealth vim.deprecated.
- Plenary log.lua:82 and Bufferline highlights.lua:66 called vim.F.if_nil. The replacement is vim.nonnil. A temporary global alias plus the yank change cleared that check in a headless test. No patch was persisted. Avoid a permanent global override. The same run hit a parser write restriction, so repeat the full test in a writable profile.
- Telescope was moved off 0.1.x. The installed version still uses Plenary extensively. Check upstream PR https://github.com/nvim-telescope/telescope.nvim/pull/3647 and the actual selected revision before dropping it. Plenary announced retirement in April 2026. Its critical-fix window ended June 30. todo-comments search also needs it. LazyGit has fallback code, Alpha uses dashboard rather than theta, and autopairs and autotag conditionally use Plenary for debug logs. Keep Telescope initially if practical.
- Tree-sitter uses the legacy nvim-treesitter.configs interface. Check parser and textobject compatibility together before changing branches. Verify telescope-fzf-native builds or falls back cleanly.
- Mason occupied about 1.9 GB. Five launchers had stale interpreter paths after a macOS home rename. The affected commands were isort, yamllint, systemd-language-server, djlsp and rpm_lsp_server. isort failed to run. Reinstall required packages in the isolated profile instead of copying virtualenvs. Verify executable versions. eslint_d was configured but absent from the inspected shell PATH and Mason bin.
- Conform runs isort then Black for Python. Bash tools were mapped to bash, so verify actual sh filetypes. Test Helm templates outside charts/*/templates too. Verify Prettier never rewrites Go templates. Confirmed preference: preserve formatting on save by default. Respect project formatter configuration and explicit opt-outs; apply the same policy to manual formatting. Prevent duplicate diagnostics from LSP and nvim-lint.

## Candidate design

Confirmed formatting decision: formatting on save is required for configured, supported filetypes. Keep `<leader>mp` for manual formatting. Use one formatting coordinator and shared eligibility rules, prevent Prettier from rewriting Helm/Go templates, respect project configuration and explicit exclusions, and allow saving when an optional formatter is unavailable. This supersedes earlier manual-first proposals.

Confirmed baseline: lazy.nvim with simple startup loading (`lazy=false`), Neovim 0.13 initially, retain Telescope/nvim-cmp in later stages, and optional Mason installation through an explicit setup step. Use ordinary Lua module functions for options and argument passing. The foundation and navigation/Git stages are implemented and tested; see `docs/foundation.md` and `docs/navigation-git.md`. Launch through `scripts/nvim-dev`, which sets NVIM_APPNAME=nvim-dev and keeps data/state/cache under `.profile/` inside the repository. Plain NVIM_APPNAME=nvim-dev without the launcher is rejected if its writable paths escape the checkout. The live installation remains untouched.

Confirmed requirement: depersonalize configuration paths and Lua module names. Do not carry the existing `randall` namespace into the candidate. Use neutral names such as `core`, `config`, `plugins` and `languages`. Audit references to existing live paths may retain `randall` as factual source evidence; leave the live installation untouched.

Use small Lua modules, native APIs where practical and explicit dependencies. Proposed paths are init.lua, lua/core/{options,keymaps,autocmds,diagnostics}.lua, lua/config/, lua/plugins/{editor,navigation,completion,git,ui}/, lua/languages/, after/lsp/, after/ftplugin/, ftplugin/, tests/ and scripts/. Document setup, minimum versions, upgrades and recovery in README.md. Commit the chosen manager’s lock data.

Preserve gR, gD, gd, gi, gt, K, [d, ]d and leader mappings ca, rn, D, d, rs, mp and l. Verify the leader and all remaining bindings from source. Evaluate nvim-cmp versus blink.cmp and selected Snacks features only where there is a concrete benefit. No distribution or wholesale plugin replacement is planned.

Prioritize Terraform/OpenTofu, Kubernetes YAML and Helm, Bash, Python, Go, Ansible, Docker, JSON and Git. Add CI workflows, SQL, Markdown, Lua and other languages as needed. Separate optional tool installation from ordinary startup.

## Acceptance and rollback

- Smoke-test fresh bootstrap, second startup offline, missing optional tools, actual file opens, yanks, picker search, completion, diagnostics, Git hunks and LSP navigation. Exercise representative .tf, shell, Python, Go, YAML and Helm files in disposable fixtures. Compare saved content and Git diffs. Check interactive behavior in WezTerm as well as headless logs.
- Record tested OS, Neovim, plugin, parser and external tool versions separately. A plugin lockfile alone cannot restore all of these. Mark untested platforms explicitly.
- Keep ordinary nvim available throughout. If the candidate fails, close it and return to plain nvim. Before any cutover, back up the live profile, test restoration in isolation and tag the verified candidate. Keep promotion a separate decision. Do not overwrite the daily profile during this rebuild.

## Locked plugin inventory

Generated from the live lockfile at handoff. These are observed revisions, not recommended pins.

| Plugin | Branch | Commit |
|---|---|---|
| Comment.nvim | master | e30b7f2008e52442154b66f7c519bfd2f1e32acb |
| LuaSnip | master | 642b0c595e11608b4c18219e93b88d7637af27bc |
| alpha-nvim | main | 764cb9e230ac64c22074085a89dfc2b59ef42ea0 |
| auto-session | main | 02a5588f677970a9bc784115c62bef9e5855499b |
| bufferline.nvim | main | 655133c3b4c3e5e05ec549b9f8cc2894ac6f51b3 |
| cmp-buffer | main | b74fab3656eea9de20a9b8116afa3cfc4ec09657 |
| cmp-nvim-lsp | main | cd4ee08a988deb47ac3726f418fb27fe1a95729d |
| cmp-path | main | c642487086dbd9a93160e1679a1327be111cbc25 |
| cmp_luasnip | master | 98d9cb5c2c38532bd9bdb481067b20fea8f32e90 |
| conform.nvim | master | d016443b1275c990cb7b278777e1129ee403191f |
| doing.nvim | main | 83a0b110d9b6655172695238e066e2e513e78aaf |
| dressing.nvim | master | 2d7c2db2507fa3c4956142ee607431ddb2828639 |
| friendly-snippets | main | 7a1c9f7897a4eb078b157a04c7af81e5869215b1 |
| gitsigns.nvim | main | 18afa45c4ca6dc8aaf6dacaca7559fc5c290cb48 |
| indent-blankline.nvim | master | 241f445e6b6e71880a5c535d450e36d9e85c9f61 |
| lazy.nvim | main | 306a05526ada86a7b30af95c5cc81ffba93fef97 |
| lazygit.nvim | main | 8557434b285217fd0e284da252638567cebb3240 |
| lspkind.nvim | master | c7274c48137396526b59d86232eabcdc7fed8a32 |
| lualine.nvim | master | 221ce6b2d999187044529f49da6554a92f740a96 |
| mason-lspconfig.nvim | main | 761d376b5fbe6b21f659432ffadc1205c660176c |
| mason-tool-installer.nvim | main | 443f1ef8b5e6bf47045cb2217b6f748a223cf7dc |
| mason.nvim | main | 2a6940af80375532e5e9e7c1f2fc6319a1b7a69d |
| nerdy.nvim | main | 313260b2dd2054b6fc7327fe70f3e0aa06aa7cb8 |
| nvim-autopairs | master | 3172f40c16563db871a58f20d205c710ad782311 |
| nvim-cmp | main | fe29aba4117227a6df637bc41e4b4fb4e98864a0 |
| nvim-jdtls | master | 6e9d953f0b82bccdb834cfde0e893f3119c22592 |
| nvim-lint | master | 232133d6aac0863e839abd81260c37da4c03f051 |
| nvim-lspconfig | master | 6b6f65de414c5e5962ce4f68e2a73bb4affcf334 |
| nvim-surround | main | 2e93e154de9ff326def6480a4358bfc149d5da2c |
| nvim-tree.lua | master | 61f0f36f1bca2447b5c96b7e147c20ad5aa53a70 |
| nvim-treesitter | master | cf12346a3414fa1b06af75c79faebe7f76df080a |
| nvim-treesitter-textobjects | master | 5ca4aaa6efdcc59be46b95a3e876300cfead05ef |
| nvim-ts-autotag | main | dbecc3dacf47cfb6a68c444fc2243034986a61ee |
| nvim-ts-context-commentstring | main | 6141a40173c6efa98242dc951ed4b6f892c97027 |
| nvim-web-devicons | master | f7a6f1276208888ccea56ffb0f28cf4262b6b3ba |
| onedark.nvim | master | d2f3498662c69e5853a0a628160a979eba0b3d56 |
| plenary.nvim | master | 74b06c6c75e4eeb3108ec01852001636d85a932b |
| substitute.nvim | main | 0d2077398552f069abccbd964a26dd7cd26882cd |
| telescope-fzf-native.nvim | main | b25b749b9db64d375d782094e2b9dce53ad53a40 |
| telescope.nvim | master | 1e1bab730218eaf97fce743be3f56e51075928ac |
| todo-comments.nvim | main | 31e3c38ce9b29781e4422fc0322eb0a21f4e8668 |
| trouble.nvim | main | 2013559c707ee997a205b29fb21cdde058bb9ad7 |
| vim-fugitive | master | 3b753cf8c6a4dcde6edee8827d464ba9b8c4a6f0 |
| vim-maximizer | master | 2e54952fe91e140a2e69f35f22131219fcd9c5f1 |
| vim-tmux-navigator | master | fb217852efb294a50a10507fc8d53709696b6e23 |
| which-key.nvim | main | 3aab2147e74890957785941f0c1ad87d0a44c15a |
