#!/usr/bin/env python3
"""Run real installed tools against disposable candidate-only files."""
import hashlib
import json
import os
from pathlib import Path
import subprocess
import tempfile

repo = Path(__file__).resolve().parents[1]
live = Path.home() / ".config/nvim"
def snapshot():
    return {str(p.relative_to(live)): hashlib.sha256(p.read_bytes()).hexdigest()
            for p in sorted(live.rglob("*")) if p.is_file()}
before = snapshot()
fixture = Path(tempfile.mkdtemp(prefix="language-real-", dir=repo / ".profile"))
env = os.environ.copy()
for key in ("TMUX", "TMUX_PANE", "GIT_DIR", "GIT_WORK_TREE", "GIT_INDEX_FILE"):
    env.pop(key, None)
env.update(GIT_CONFIG_GLOBAL=os.devnull, GIT_CONFIG_NOSYSTEM="1")
subprocess.run(["git", "init", "-q", str(fixture)], env=env, check=True)
env["LANGUAGE_FIXTURE"] = str(fixture)
env["LANGUAGE_REPORT"] = str(fixture / "results.json")
with (fixture / "editor.log").open("w") as log:
    process = subprocess.run([str(repo / "scripts/nvim-dev"), "--headless", "-i", "NONE",
                              '+lua dofile(vim.fn.stdpath("config") .. "/tests/languages.lua")'],
                             cwd=repo, env=env, stdout=log, stderr=subprocess.STDOUT, timeout=100)
report = json.loads(Path(env["LANGUAGE_REPORT"]).read_text())
assert process.returncode == 0 and report["ok"], report.get("error", report)
assert snapshot() == before, "Live configuration changed"
report["live_config_unchanged"] = True
target = repo / "docs/language-real-results.json"
target.write_text(json.dumps(report, indent=2) + "\n")
print("Passed", len(report["checks"]), "real language checks; report:", target)
