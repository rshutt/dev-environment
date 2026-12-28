# Status bar

Restored 16 December 2026 on `codex/neovim-statusline`, branched from the merged
completion stage on main. The candidate now has 22 locked packages.

`lua/config/statusline.lua` preserves the live lualine configuration: OneDark
theme, default left sections (mode, branch, diff, diagnostics, filename), and
right sections with Lazy's update indicator followed by encoding, file format,
filetype, progress and cursor position. It preserves lualine's default per-window
status bars and inactive-window filename/location layout. No keybindings change.
The top tab bar and tmux status bar are separate and were not changed here.

The Lazy indicator appears only when Lazy has cached update information.
Background update checks remain disabled; `:Lazy check` explicitly checks for
updates. No status-bar rendering triggers downloads. Git and diagnostics fields
show information when the current buffer has it; language servers remain a
later stage.

The plugin is pinned to the audited live revision
`221ce6b2d999187044529f49da6554a92f740a96`, with the existing devicons dependency
and startup loading. Core retains `showmode=true` as a fallback, and successful
lualine setup switches it off so the mode is not duplicated below the bar.
Nerd Font glyph appearance depends on the terminal font, as in the live setup.

A disposable smoke script evaluated actual active/inactive rendered status
lines on Neovim 0.13/macOS arm64. It verified mode, current branch, filename,
encoding, filetype, cursor location and an injected diagnostic, with no startup
messages. See [rendered results](statusline-results.json). The core bootstrap,
offline startup, missing-tool and profile-guard suite was also run with the new
lockfile. Visual acceptance in the user's terminal and Linux/WSL2 remain open.

Upstream [configuration defaults](https://github.com/nvim-lualine/lualine.nvim/blob/221ce6b2d999187044529f49da6554a92f740a96/README.md#default-configuration)
describe the sections inherited from the original setup.
