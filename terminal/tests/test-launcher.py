"""Verify launcher paths and arguments when invoked directly or through symlinks."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

repo = Path(__file__).resolve().parents[2]
with tempfile.TemporaryDirectory(prefix="terminal-launcher-") as temporary:
    root = Path(temporary).resolve()
    checkout = root / "repo with spaces"
    shutil.copytree(repo / "terminal", checkout / "terminal")
    launcher = checkout / "terminal/terminal-dev"
    binaries = root / "bin"
    binaries.mkdir()
    trace = root / "trace.json"
    stub = f"#!{sys.executable}\n" + '''import json, os, sys
from pathlib import Path
keys = ("NVIM_DEV_TERMINAL_ROOT", "NVIM_DEV_TMUX_CONFIG", "NVIM_DEV_TERMINAL_STATE", "ZDOTDIR", "DEV_ENV_PLAIN_FONTS")
Path(os.environ["LAUNCHER_TEST_TRACE"]).write_text(json.dumps({
    "args": sys.argv[1:], "environment": {key: os.environ.get(key) for key in keys}
}))
'''
    for name in ("zsh", "tmux"):
        executable = binaries / name
        executable.write_text(stub)
        executable.chmod(0o700)
    absolute = binaries / "terminal-absolute"
    absolute.symlink_to(launcher)
    relative = binaries / "terminal-relative"
    relative.symlink_to(Path("../repo with spaces/terminal/terminal-dev"))
    chained = binaries / "terminal-chained"
    chained.symlink_to("terminal-relative")
    env = os.environ.copy()
    env.update(PATH=str(binaries) + os.pathsep + env.get("PATH", ""), LAUNCHER_TEST_TRACE=str(trace))
    env.pop("DEV_ENV_PLAIN_FONTS", None)
    invocations = (
        str(launcher), "./repo with spaces/terminal/terminal-dev",
        str(absolute), str(relative), "terminal-chained",
    )
    for plain_fonts in (False, True):
        for invocation in invocations:
            for arguments in ([], ["tmux"], ["tmux", "list-sessions"]):
                subprocess.run([invocation, *(["--plain-fonts"] if plain_fonts else []), *arguments], cwd=root, env=env, check=True, timeout=10)
                result = json.loads(trace.read_text())
                config = checkout / "terminal/tmux/tmux.conf"
                assert result["environment"]["NVIM_DEV_TMUX_CONFIG"] == str(config)
                assert config.is_file()
                assert result["environment"]["NVIM_DEV_TERMINAL_ROOT"] == str(checkout / "terminal")
                assert result["environment"]["NVIM_DEV_TERMINAL_STATE"] == str(checkout / ".profile/terminal")
                assert result["environment"]["ZDOTDIR"] == str(checkout / "terminal/zsh")
                if arguments:
                    expected = ["-S", str(checkout / ".profile/terminal" / ("tmux-plain.sock" if plain_fonts else "tmux.sock")), "-f", str(config)]
                    expected += arguments[1:] or ["new-session", "-A", "-s", "dev"]
                else:
                    expected = ["-i"]
                assert result["args"] == expected, result
                assert result["environment"]["DEV_ENV_PLAIN_FONTS"] == ("1" if plain_fonts else None)
print("30 launcher cases passed, including absolute, relative, chained and PATH symlinks")
