# Minimal editor foundation

This document describes the first foundation checkpoint. [Navigation and Git](navigation-git.md) have since been added; the current candidate contains 13 locked packages. The original two-package foundation results below are historical. Launch from this checkout with:

```sh
./scripts/nvim-dev
```

The checkout must be named nvim-dev so the app's config path identifies this
directory. The launcher can be called by absolute path from any working
directory. It preserves that working directory for file/project operations.

## Implemented scope

- Neovim 0.13 minimum, neutral core/config/plugins modules and explicit setup functions.
- Existing numbering, two-space base indentation, search, clipboard preference, split direction, visible whitespace, color column and disabled swapfiles.
- Space leader; insert jk; search clearing; numeric increment/decrement; split/tab controls; terminal escape. Space-tf now passes filenames as literal command arguments, including spaces and pipe characters.
- Native vim.hl.hl_op yank highlighting with an idempotent autocmd group.
- Existing diagnostic signs, Space-d, [d and ]d. Diagnostic navigation is now global so non-LSP diagnostics can use it too. Picker/LSP-dependent keys arrive with those features.
- Lazy's management UI and startup-loaded OneDark. The lockfile contains only these two audited revisions; it does not copy the live 46-plugin lock into a partial candidate.
- Exact manager bootstrap revision taken from the committed lockfile. A subsequent reviewed Lazy upgrade updates that lock, so there is no second hardcoded revision to change in the bootstrap code.
- Background update checks, automatic project specs and LuaRocks/package discovery disabled. No Mason or language-tool installation occurs.

showmode is temporarily enabled because the dedicated statusline is not restored
yet. The theme keeps the familiar cursor underline and color-column background.
Plugin configuration uses current, supported options rather than copying the
old theme's unrelated/obsolete settings.

## Isolation

| Path | Location |
|---|---|
| Config | This checkout |
| Plugin data | .profile/data/nvim-dev/ |
| State and logs | .profile/state/nvim-dev/ |
| Cache | .profile/cache/nvim-dev/ |
| Disposable tests | .audit-work/foundation/ |

The launcher checks existing profile ancestors before starting Neovim. Lua then
checks canonical standard paths and existing plugin directories before
bootstrap/updates can write through them. A direct invocation with the wrong
app name or external writable paths fails with launcher instructions. Tests
prove symlinked data and plugin directories are rejected without writing to
their targets. These checks protect the development layout; they are not a
sandbox for arbitrary third-party plugin code.

## Verification

`python3 scripts/test-foundation.py` passed nine integration cases. Fresh and
offline startup plus missing-optional-tool startup each run 46 assertions on
actual initialized Neovim, covering options, keys, file opens, literal filenames,
split/tab actions, yank behavior, no duplicate hooks, no deprecated yank calls
and the two expected startup-loaded packages. Offline runs log/reject Git
network operations; they recorded none. The restricted tool PATH contains only
the launcher requirements and Git, with no formatter, LSP, picker or compiler
tools available.

Failure cases cover an offline first launch, failed Git invocation, missing or
invalid manager lock data, and symlinked data/plugin paths. Manager bootstrap
failures preserve core mappings and clean up their own temporary checkout.

The actual candidate also bootstrapped the locked manager and theme from
GitHub successfully. A terminal UI session opened Lazy's dashboard and reported
one attached UI and the lazy buffer filetype. This is a terminal smoke test, not
a WezTerm-specific visual acceptance check. The headless suite explicitly does
not claim to render Lazy's dashboard.

After a real yank, completed `:checkhealth lazy vim.deprecated` checks reported
no errors or warnings and no deprecated functions detected.

[Automated results](foundation-test-results.json) and
[actual-profile smoke evidence](foundation-profile-results.json) record the
checks. The original live configuration hashes remained unchanged.

## Next stages and limits

Navigation and Git are implemented in the next checkpoint. Completion, supported
Tree-sitter/textobjects and language modules with explicit optional provisioning
come next. Formatting on save is
a confirmed requirement and will be added with one coordinated formatting
policy, shared manual/save eligibility and Helm protection. It is not active in
the minimal foundation yet; no formatting hooks or language servers are started.

Linux, WSL2, real LSP workflows, interactive clipboard providers and WezTerm
visual/key behavior remain untested. Keep the daily profile available. Promotion,
backup/restoration and cutover remain separate decisions.
