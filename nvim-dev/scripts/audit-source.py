#!/usr/bin/env python3
"""Collect inert Lua declaration evidence, with all writes in .audit-work."""
import json
import os
from pathlib import Path
import subprocess

repo = Path(__file__).resolve().parents[1]
work = repo / ".audit-work" / "source"
env = os.environ.copy()
for name in ("CONFIG", "DATA", "STATE", "CACHE"):
    path = work / name.lower()
    path.mkdir(parents=True, exist_ok=True)
    env[f"XDG_{name}_HOME"] = str(path)
env.update(NVIM_APPNAME="nvim-dev", AUDIT_LIVE_CONFIG=str(Path.home() / ".config/nvim"),
           AUDIT_PLUGIN_ROOT=str(Path.home() / ".local/share/nvim/lazy"),
           AUDIT_SOURCE_OUTPUT=str(repo / "docs/source-evidence.json"))
subprocess.run(["nvim", "--headless", "-u", "NONE", "-i", "NONE", "-l",
                str(repo / "scripts/audit-source.lua")], cwd=repo, env=env, check=True, timeout=30)
path = repo / "docs/source-evidence.json"
data = json.loads(path.read_text())
path.write_text(json.dumps(data, indent=2, sort_keys=True) + "\n")
print(f"{len(data['specs'])} spec declarations; {len(data['maps'])} explicit maps")
print("Proxy collection errors:", data["errors"])
print("Syntax errors:", {k: v for k, v in data["syntax"].items() if v != "ok"})
