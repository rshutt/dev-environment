# Configuration style, module arguments and upgrades

The examples below illustrate both managers. Miranda confirmed lazy.nvim with simple startup loading; the [foundation](foundation.md) is now implemented. The native examples remain comparison material.

## Equivalent configuration

Both managers can support straightforward startup loading. These examples omit bootstrap/recovery and lockfile details to show the configuration difference.

Lazy declares the plugin and its options together:

```lua
require("lazy").setup({
  {
    "lukas-reineke/indent-blankline.nvim",
    lazy = false,
    main = "ibl",
    opts = { indent = { char = "┊" } },
  },
})
```

Lazy uses main to identify the plugin module, then calls its setup function with opts. Explicit lazy=false loads it during startup, even though the manager is named Lazy. See [Lazy specifications](https://lazy.folke.io/spec).

Native management registers the package and calls setup explicitly:

```lua
vim.pack.add({
  { src = "https://github.com/lukas-reineke/indent-blankline.nvim" },
})

require("ibl").setup({ indent = { char = "┊" } })
```

The native package API makes modules available; it does not interpret Lazy's opts/config/dependencies fields. With a simple loading policy we can register packages in one place and configure them through ordinary Lua calls. We would commit the native lockfile rather than rely on whatever revision happens to be newest. See [native package management](https://neovim.io/doc/user/pack/).

## Passing arguments to our modules

This is ordinary Lua, independent of manager choice. require loads a module and returns its exported value; call an exported function to pass options. Successfully required modules are cached, but calling setup again still executes setup again. Do not rely on require caching to prevent duplicate setup/autocommands. See [Lua require](https://www.lua.org/manual/5.1/manual.html#pdf-require).

```lua
-- lua/config/indent.lua
local M = {}

function M.setup(opts)
  require("ibl").setup(opts or {})
end

return M
```

Native caller:

```lua
require("config.indent").setup({
  indent = { char = "┊" },
})
```

Lazy caller, when a local wrapper has a useful responsibility:

```lua
{
  "lukas-reineke/indent-blankline.nvim",
  lazy = false,
  opts = { indent = { char = "┊" } },
  config = function(_, opts)
    require("config.indent").setup(opts)
  end,
}
```

Lazy supplies opts to its callback and can merge options from related specs. Native code passes arguments directly, using a merge explicitly only when needed. Neither changes Lua's module semantics. For a trivial pass-through wrapper, prefer the shorter direct plugin setup instead of creating another file.

For shared settings, pass a small options table to the modules that need it. Keep private machine overrides out of Git and avoid mutable globals for configuration flow. Global setup normally runs once; ftplugin files are sourced per buffer and can call an exported attach({ bufnr = ..., ... }) function when buffer-specific behavior is needed. Language activation should still follow filetypes and project roots; eager plugin loading does not mean starting every language server in every buffer.

## Upgrades and the native UI

Lazy's UI supports inspecting plugins, checking/updating individual or all plugins, viewing logs, rebuilding and restoring the lockfile. :Lazy update updates the lockfile; :Lazy restore restores recorded revisions. We would keep upgrades deliberate, test the changed candidate, and commit the reviewed lockfile. No need to turn on background update checks just to use the UI. See [Lazy usage](https://lazy.folke.io/usage).

vim.pack also has a UI in the installed 0.13; it is a review buffer rather than Lazy's full management dashboard:

| Operation | Native command / interaction |
|---|---|
| Download and review updates | :packupdate |
| Review one plugin | :packupdate plugin-name |
| Browse locally known package information without downloading | :packupdate ++offline |
| Move between plugin sections | [[ and ]] |
| List plugin sections | gO |
| Review commits/links/actions | K, gx and code actions, where provided |
| Apply reviewed changes | :write in the confirmation buffer |
| Decline | :quit in the confirmation buffer |
| Restore a prior lockfile | Restore the Git-tracked lockfile, restart, then :packupdate ++offline ++lockfile and review |

Avoid the bang form when review is desired: :packupdate! skips confirmation. Follow upgrades with a restart and behavior checks. Native build hooks still need to handle the selected compiled plugins. See [native update UI and commands](https://neovim.io/doc/user/pack/#vim.pack-commands).

For either manager, a tracked branch or version range states which updates are eligible; the lockfile records the tested revision. A fixed commit in a specification deliberately freezes eligibility until that specification is changed. Plugin upgrades, parser/tool upgrades and edits to our own Lua files are separate versioning concerns. The managers update external plugins; our own configuration is maintained in this Git repository.

## Remaining architecture decisions

Only discuss decisions that affect behavior or maintenance before implementing them. Suggested defaults:

| Decision | Recommendation | Tradeoff to discuss |
|---|---|---|
| Supported Neovim version | Confirmed: target the installed 0.13 initially; revisit if another machine requires older releases | Wider version support needs an explicit compatibility/test matrix |
| Module organization | Small purpose-based modules with explicit setup arguments; neutral names | Shared options only where useful; avoid a generic configuration framework |
| LSP and completion | Native LSP APIs plus nvim-lspconfig definitions; keep cmp initially | A native/Blink completion switch changes insert behavior and should be a separate trial |
| Syntax/parser stack | Migrate Tree-sitter and textobjects together to supported APIs | Parser binaries and query versions need their own validation |
| Tool provisioning | Confirmed: optional setup command, system/project executables and optional Mason; installation comes in the language stage | Convenient provisioning versus employer permissions and reproducibility |
| Formatting/diagnostics | Formatting on save is required (confirmed); preserve manual formatting and define per-language diagnostic producers | Respect project configuration and explicit exclusions; share Helm safeguards across save/manual formatting |
| Plugin selection/UI | Preserve familiar navigation/Git/UI first; remove/replace by demonstrated benefit | Archived/retired dependencies require contained migration; a low plugin count is not the objective |
| Upgrade workflow | Deliberate reviewed updates, committed lock, restart, tests and recovery instructions | Lazy's full UI convenience versus native package management's smaller external footprint |

Neutral names, isolation from the live installation and preservation of familiar keybindings are already established requirements, not reopened decisions.
