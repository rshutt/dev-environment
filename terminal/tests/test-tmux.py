"""Load terminal configuration on an isolated server with the chosen tmux binary."""
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

repo = Path(__file__).resolve().parents[2]
binary = shutil.which(sys.argv[1] if len(sys.argv) > 1 else "tmux")
assert binary, "tmux executable not found"


def exercise(with_plugins, plain_fonts):
    with tempfile.TemporaryDirectory(prefix="tmux-config-") as temporary:
        root = Path(temporary)
        socket = root / "socket"
        config = repo / "terminal/tmux/tmux.conf"
        plugins = root / "plugins"
        local = root / "local"
        local.mkdir()
        env = os.environ.copy()
        env.pop("TMUX", None)
        env.update(
            NVIM_DEV_TERMINAL_ROOT=str(repo / "terminal"),
            NVIM_DEV_TMUX_CONFIG=str(config),
            NVIM_DEV_TERMINAL_LOCAL=str(local),
            TMUX_PLUGIN_MANAGER_PATH=str(plugins),
            DEV_ENV_PLAIN_FONTS="1" if plain_fonts else "0",
            TPM_TEST_TRACE=str(root / "trace"),
        )
        if with_plugins:
            (plugins / "tpm").mkdir(parents=True)
            tpm = plugins / "tpm/tpm"
            tpm.write_text('#!/bin/sh\nprintf "%s" "$XDG_CONFIG_HOME" > "$TPM_TEST_TRACE"\n')
            tpm.chmod(0o700)
            (local / "tmuxline.conf").write_text('set -g status-left "snapshot fixture"\n')

        def tmux(*args, check=True):
            result = subprocess.run(
                [binary, "-S", str(socket), *args], env=env,
                text=True, capture_output=True, timeout=15,
            )
            if check:
                assert result.returncode == 0 and not result.stderr, result.stderr
            return result.stdout.strip()

        try:
            tmux("-f", str(config), "new-session", "-d", "-s", "fixture", "sleep 60")
            # Re-source reports configuration errors directly even without a client.
            tmux("source-file", str(config))
            assert tmux("show-options", "-gv", "prefix") == "C-a"
            keys = tmux("list-keys", "-T", "prefix")
            assert "split-window -v" in keys and "split-window -h" in keys
            if not with_plugins:
                assert "#S" in tmux("show-options", "-gv", "status-left")
                assert "#h" in tmux("show-options", "-gv", "status-right")
                assert "#I" in tmux("show-window-options", "-gv", "window-status-current-format")
                assert "#98c379" in tmux("show-options", "-gv", "status-left")
                status = tmux("show-options", "-gv", "status-left") + tmux("show-options", "-gv", "status-right")
                assert status.isascii() == plain_fonts, status
            if with_plugins:
                assert (root / "trace").read_text() == str(repo / "terminal")
                assert "bindings/install_plugins" in keys
                assert "bindings/update_plugins" in keys
                assert "bindings/clean_plugins" in keys
                assert tmux("show-options", "-gv", "status-left") == "snapshot fixture"
            tmux("split-window", "-h", "sleep 60")
            assert len(tmux("list-panes").splitlines()) == 2
        finally:
            tmux("kill-server", check=False)


for plain_fonts in (False, True):
    exercise(False, plain_fonts)
    exercise(True, plain_fonts)
print(subprocess.check_output([binary, "-V"], text=True).strip(), "configuration checks passed")
