"""Verify Neovim launcher symlinks, arguments, and profile containment."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

repo = Path(__file__).resolve().parents[1]
with tempfile.TemporaryDirectory(prefix="nvim-launcher-") as temporary:
    root = Path(temporary).resolve()
    checkout = root / "repo with spaces/nvim-dev"
    (checkout / "scripts").mkdir(parents=True)
    shutil.copy2(repo / "scripts/nvim-dev", checkout / "scripts/nvim-dev")
    (checkout / "init.lua").write_text("-- fixture\n")
    launcher = checkout / "scripts/nvim-dev"
    binaries = root / "bin"
    binaries.mkdir()
    trace = root / "trace.json"
    stub = f"#!{sys.executable}\n" + '''import json, os, sys
from pathlib import Path
keys = ("DEV_ENV_PLAIN_FONTS", "NVIM_APPNAME", "NVIM_LOG_FILE", "XDG_CONFIG_HOME", "XDG_DATA_HOME", "XDG_STATE_HOME", "XDG_CACHE_HOME")
Path(os.environ["LAUNCHER_TEST_TRACE"]).write_text(json.dumps({
    "args": sys.argv[1:], "environment": {key: os.environ.get(key) for key in keys}
}))
'''
    executable = binaries / "nvim"
    executable.write_text(stub)
    executable.chmod(0o700)
    absolute = binaries / "nvim-absolute"
    absolute.symlink_to(launcher)
    relative = binaries / "nvim-relative"
    relative.symlink_to(Path("../repo with spaces/nvim-dev/scripts/nvim-dev"))
    chained = binaries / "nvim-chained"
    chained.symlink_to("nvim-relative")
    env = os.environ.copy()
    env.update(
        PATH=str(binaries) + os.pathsep + env.get("PATH", ""),
        LAUNCHER_TEST_TRACE=str(trace), NVIM_LOG_FILE=str(root / "external.log"),
    )
    env.pop("DEV_ENV_PLAIN_FONTS", None)
    invocations = (
        str(launcher), "./repo with spaces/nvim-dev/scripts/nvim-dev",
        str(absolute), str(relative), "nvim-chained",
    )
    for plain_fonts in (False, True):
        for invocation in invocations:
            for arguments in ([], ["file with spaces.yaml", "+set number"]):
                subprocess.run([invocation, *(["--plain-fonts"] if plain_fonts else []), *arguments], cwd=root, env=env, check=True, timeout=10)
                result = json.loads(trace.read_text())
                assert result["args"] == ["-u", str(checkout / "init.lua"), *arguments]
                expected = {
                    "NVIM_APPNAME": "nvim-dev", "NVIM_LOG_FILE": None,
                    "DEV_ENV_PLAIN_FONTS": "1" if plain_fonts else None,
                    "XDG_CONFIG_HOME": str(checkout.parent),
                    "XDG_DATA_HOME": str(checkout / ".profile/data"),
                    "XDG_STATE_HOME": str(checkout / ".profile/state"),
                    "XDG_CACHE_HOME": str(checkout / ".profile/cache"),
                }
                assert result["environment"] == expected, result
    # Following the launcher symlink must still enforce profile containment.
    (checkout / ".profile").mkdir()
    outside = root / "external-cache"
    outside.mkdir()
    (checkout / ".profile/cache").symlink_to(outside)
    trace.unlink()
    rejected = subprocess.run([str(chained)], cwd=root, env=env, text=True, capture_output=True, timeout=10)
    assert rejected.returncode != 0 and "Profile path leaves this checkout" in rejected.stderr
    assert not trace.exists(), "Neovim should never launch with an escaping cache path"
print("20 launcher cases and symlinked-cache rejection passed")
