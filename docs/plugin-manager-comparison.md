# Plugin manager evaluation and decision

**Selected: lazy.nvim with simple startup loading.** Miranda confirmed the baseline and authorized the foundation. The candidate now bootstraps the locked manager and OneDark; [foundation checks](foundation.md) cover the actual implementation. The comparison and earlier manager experiments below remain the evidence for the decision.

Manager choice and loading policy are separate. Lazy loads the selected plugins at startup through explicit lazy=false specs while managing upgrades and lock restoration. [Configuration examples, module arguments and upgrade UI](configuration-design.md) explain both options.

## Evidence and comparison

The installed Neovim 0.13.0 runtime doc/pack.txt and locked lazy.nvim doc/lazy.nvim.txt govern this comparison. [Native online documentation](https://neovim.io/doc/user/pack.html) and [Lazy documentation](https://lazy.folke.io/) are supplementary. The isolated GitHub clone of lazy.nvim resolved to the same 306a05526ada86a7b30af95c5cc81ffba93fef97 commit as the live installation; it was not substituted with an untested upgrade.

| Concern | lazy.nvim | vim.pack in installed 0.13 |
|---|---|---|
| Bootstrap | Pin and install external manager, then plugins | Manager included; Git required for plugins |
| Pinning | lazy-lock.json; fresh lock restore tested | nvim-pack-lock.json; fresh lock restore tested |
| Dependencies | Declarative dependencies and sequencing | Explicit ordering; manifests add metadata/health, not conversion of current specs |
| Lazy loading | Existing event, command, key, ft and module support | Custom load functions and triggers; eager loading is simpler where appropriate |
| Native builds | build declarations | PackChanged hooks registered before first pack operation; wait/check failure |
| Offline second startup | Passed with checker disabled and present plugins | Passed with present plugins |
| Offline restore | Restored local revision in fixture but attempted fetches and emitted blocked-operation output | Passed explicit offline=true, target=lockfile with no network attempts |
| Rollback safety | Verify actual checkout and build, not process exit alone | Same; headless invalid-target case retained prior checkout without top-level Lua error |
| UI coupling | Existing lualine uses lazy.status | Replace that component or remove manager-specific status |
| Portability | Manager supports older Neovim, but selected plugins determine actual minimum | Native API depends on Neovim version; 0.13 behavior must not be assumed on older installs |
| Local maintenance | More external manager code, less local loading code | Less external manager code, explicit local lifecycle code |

Both options require pinned plugins, optional external tools and documented recovery. Neither lockfile restores Neovim, tool virtualenvs, parser binaries or native build outputs by itself.

## Experiments run

Tested on Darwin arm64, Neovim 0.13.0, Git as recorded in [results](manager-experiment-results.json), Apple clang 21.0.0. All writable config/data/state/cache paths were redirected under .audit-work in this repository and NVIM_APPNAME=nvim-dev was set. No live profile was launched.

The manager suite uses identical local Git fixtures with two revisions, an explicit dependency assertion and a compiled C executable. It checks 14 cases per manager:

- Fresh install pinned to revision 1; fresh profile restored from saved lock.
- Second offline startup; event, command and key loading; repeated triggers load once.
- Update to revision 2, offline restore attempt, normal restore, and startup after restore. Actual checkout, loaded version and compiled executable output are compared.
- Missing make, missing compiler and failed make target. A shared test build wrapper records the failure and allows a feature fallback; these outcomes do not mean either manager automatically supplies a fallback for arbitrary plugins.
- An absent revision in an existing checkout, and a fresh profile with an unavailable locked revision while Git network operations are blocked. Existing checkout remained at the previous revision; fresh missing dependencies could not be installed. Failure output and actual revisions must be checked, not just Neovim's exit code.

The offline Git wrapper rejects clone/fetch/pull/ls-remote, logs each attempted operation and exits nonzero. This distinguishes successful offline startup from an operation that merely tolerated a failed fetch. Fixture installs from file URLs are not presented as fresh network tests.

Separate [real-plugin tests](real-plugin-results.json) installed the exact pinned nvim-surround revision from GitHub into a fresh profile for each manager, checked the actual Git revision and default ys mapping, then repeated startup with Git network operations blocked. All four cases passed. These are representative plugin smoke tests, not interactive acceptance of all 46 plugins.

A [true init.lua startup test](startup-loading-results.json) checks a subtle native-loading issue: load=false adds a package to runtimepath and normal startup can source its plugin scripts. It did not defer the fixture and even hit the dependency-order assertion. A custom no-op load function kept scripts off runtimepath until the explicit trigger; that approach and Lazy's event loader both passed actual startup. The main manager suite uses the corrected custom loader. This test is separate from the post-startup -l API harness.

The [fzf test](fzf-experiment-results.json) built a copy of the pinned telescope-fzf-native source, successfully loaded the extension, then disabled its generated binary in a separate process. A protected extension load recovered with Telescope's Lua sorter. The live configuration currently loads the extension unconditionally; the fallback remains a proposed candidate change.

## Reproduction and limits

Run from this repository; Python 3, Neovim, Git, make and a C compiler are needed for the full experiments. Every run allocates a new ignored .audit-work directory.

```sh
python3 scripts/manager-experiment.py --manager-source .audit-work/bootstrap/lazy.nvim
python3 scripts/manager-experiment.py --verify-results
python3 scripts/startup-loading-check.py
python3 scripts/targeted-checks.py
python3 scripts/fzf-experiment.py
```

The manager-source argument may point to a separate pinned clone. Without it the suite reads and clones the installed manager into the workspace; it does not execute that live checkout in place. The network smoke script scripts/real-plugin-experiment.py expects the separate bootstrap checkout and intentionally contacts GitHub.

Linux, WSL2, interactive WezTerm input, real LSP completion/navigation, full Tree-sitter parser upgrades, dependency deletion and every plugin's after/plugin lifecycle remain untested. No startup performance claim is made from these small fixtures. Before promotion, the selected full candidate needs the acceptance checks in PROJECT_HANDOFF.md and a tested backup/restore process.
