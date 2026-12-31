"""Check prompt output with ordinary fonts and with the default glyphs."""
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

repo = Path(__file__).resolve().parents[2]
with tempfile.TemporaryDirectory(prefix="prompt-fonts-") as temporary:
    root = Path(temporary)
    binary = root / "bin"
    binary.mkdir()
    kubectl = binary / "kubectl"
    kubectl.write_text('#!/bin/sh\nprintf "fixture"\n')
    kubectl.chmod(0o700)
    subprocess.run(["git", "init", "-q", str(root / "project")], check=True)
    env = os.environ.copy()
    env.update(PATH=str(binary) + os.pathsep + env.get("PATH", ""), PROMPT_TEST_FILE=str(repo / "terminal/zsh/promptline.zsh"))
    for plain in (False, True):
        env["DEV_ENV_PLAIN_FONTS"] = "1" if plain else "0"
        process = subprocess.run(
            [shutil.which("zsh"), "-dfc", 'COLUMNS=120; source "$PROMPT_TEST_FILE"; __promptline; print -r -- "$PROMPT"'],
            env=env, cwd=root / "project", text=True, capture_output=True, timeout=10, check=True,
        )
        assert process.stdout.isascii() == plain, process.stdout
        if plain:
            assert "git:" in process.stdout and "k8s:" in process.stdout, process.stdout
print("Default and plain-font prompt rendering passed")
