# Terminal configuration

These files live in the `dev-environment` Git checkout. Clone this repository on the
Mac or inside Fedora WSL to carry both the editor and terminal configs.
From the checkout, run:

```sh
./terminal/terminal-dev       # interactive Zsh with the saved promptline
./terminal/terminal-dev tmux  # create or attach to the dev session
./nvim-dev/scripts/nvim-dev           # launch the development editor
```

The terminal launcher uses its own Zsh startup directory, history, and tmux
socket. Its generated files live under the ignored `.profile/terminal/`.
Use `./terminal/terminal-dev tmux list-sessions` to see its tmux sessions.
The launcher leaves tmux startup explicit. It resolves symlinks, so a link to
terminal-dev in ~/bin works from any working directory.

Install Zsh and tmux through the host package manager if needed. On Fedora,
run `sudo dnf install zsh tmux git fzf zoxide`. Oh My Zsh and its custom
plugins are optional. The Zsh config finds them under `~/.oh-my-zsh` or the
directory set by `ZSH`. Install those plugins on each machine as needed.
Local shell additions can go in
`${XDG_CONFIG_HOME:-$HOME/.config}/nvim-dev-terminal/zsh.local.zsh`.

The tmux config preserves the Ctrl-A prefix, vi copy mode, pane bindings,
and plugin list. It uses terminal clipboard integration in WezTerm.
To enable the plugins, install TPM into this checkout and press **Ctrl-A I**
inside the dev session:

```sh
git clone https://github.com/tmux-plugins/tpm .profile/terminal/tmux/plugins/tpm
```

The shared OneDark status layout loads from `terminal/tmux/tmuxline.conf`
without requiring TPM. To override it on one machine, put a snapshot at `${XDG_CONFIG_HOME:-$HOME/.config}/nvim-dev-terminal/tmuxline.conf`
and press **Ctrl-A r** to reload. The local snapshot loads after TPM and the shared layout. The shared layout
uses Powerline separators, which need a compatible font in the terminal
application rendering the session.

The example in `wezterm/wezterm.lua` carries the Mac's color and font settings.
To use it with Windows WezTerm, copy it to `%USERPROFILE%\.wezterm.lua` on
Windows. It selects the first detected official Fedora WSL distro. If you
have several, set `config.default_domain` to your preferred `WSL:<name>`
from `wsl -l -q`. Install any custom fonts on the machine running WezTerm.

The tmux configuration supports tmux 2.7 and newer. To check configuration
loading, prefix and split bindings, TPM setup, and an optional status snapshot
on an isolated server, run:

    python3 terminal/tests/test-tmux.py
    python3 terminal/tests/test-tmux.py /path/to/another/tmux

Check direct and symlink-based launcher paths with:

    python3 terminal/tests/test-launcher.py
