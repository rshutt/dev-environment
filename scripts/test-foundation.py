#!/usr/bin/env python3
"""Exercise actual candidate startup with every persistent write in a copied checkout."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

repo = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser()
parser.add_argument("--network-smoke", action="store_true", help="Fresh candidate bootstrap from GitHub, then offline startup")
args = parser.parse_args()
base = repo / ".audit-work" / "foundation"
base.mkdir(parents=True, exist_ok=True)
work = Path(tempfile.mkdtemp(prefix="run-", dir=base))
real_git = shutil.which("git")
assert real_git


def command(argv, env=None, check=True):
    proc = subprocess.run(argv, env=env, cwd=repo, text=True, capture_output=True, timeout=90)
    if check and proc.returncode:
        raise RuntimeError(f"{argv}: {proc.stdout}\n{proc.stderr}")
    return proc


def snapshot():
    live = Path.home() / ".config/nvim"
    return {str(p.relative_to(live)): hashlib.sha256(p.read_bytes()).hexdigest()
            for p in sorted(live.rglob("*")) if p.is_file()}


before = snapshot()
original_lock = (repo / "lazy-lock.json").read_bytes()
sources = work / "sources"
sources.mkdir()
if not args.network_smoke:
    for name, origin in {
        "lazy.nvim": repo / ".audit-work/bootstrap/lazy.nvim",
        "onedark.nvim": Path.home() / ".local/share/nvim/lazy/onedark.nvim",
    }.items():
        assert origin.is_dir(), f"Missing fixture source: {origin}"
        command([real_git, "clone", "--local", "--no-hardlinks", str(origin), str(sources / name)])
        # The seed can itself be a partial clone. Serve filtered commit/tree
        # requests rather than trying to export absent historical blobs.
        command([real_git, "-C", str(sources / name), "config", "uploadpack.allowFilter", "true"])
        branch = json.loads(original_lock)[name]["branch"]
        command([real_git, "-C", str(sources / name), "update-ref", "refs/heads/" + branch, "HEAD"])


def checkout(name):
    path = work / name / "nvim-dev"
    path.mkdir(parents=True)
    for file in ("init.lua", "lazy-lock.json"):
        shutil.copy2(repo / file, path / file)
    for folder in ("lua", "tests"):
        shutil.copytree(repo / folder, path / folder)
    (path / "scripts").mkdir()
    shutil.copy2(repo / "scripts/nvim-dev", path / "scripts/nvim-dev")
    return path


def environment(profile, mode):
    env = os.environ.copy()
    # Override global Git configuration only in child processes, never on disk.
    env["GIT_CONFIG_GLOBAL"] = os.devnull
    env["GIT_CONFIG_NOSYSTEM"] = "1"
    for key in list(env):
        if key.startswith("GIT_CONFIG_") and key not in ("GIT_CONFIG_GLOBAL", "GIT_CONFIG_NOSYSTEM"):
            del env[key]
    if not args.network_smoke:
        env["GIT_CONFIG_COUNT"] = "2"
        for i, (name, owner) in enumerate((("lazy.nvim", "folke"), ("onedark.nvim", "navarasu"))):
            env[f"GIT_CONFIG_KEY_{i}"] = f"url.file://{sources / name}.insteadOf"
            env[f"GIT_CONFIG_VALUE_{i}"] = f"https://github.com/{owner}/{name}.git"
    blocked = profile / "blocked-git.log"
    blocked.write_text("")
    env["FOUNDATION_NETWORK_LOG"] = str(blocked)
    if mode in ("offline", "no-git", "minimal"):
        wrapper = profile / ("bin-" + mode)
        wrapper.mkdir(exist_ok=True)
        text = "#!/bin/sh\n"
        if mode in ("offline", "minimal"):
            text += 'for arg in "$@"; do\ncase "$arg" in clone|fetch|pull|ls-remote)\nprintf "%s\\n" "$*" >> "$FOUNDATION_NETWORK_LOG"; printf "Git network operation blocked\\n" >&2; exit 88;; esac\ndone\n'
            text += f'exec "{real_git}" "$@"\n'
        else:
            text += 'printf "Git deliberately unavailable\\n" >&2\nexit 127\n'
        (wrapper / "git").write_text(text)
        (wrapper / "git").chmod(0o755)
        if mode == "minimal":
            for name in ("nvim", "dirname", "basename"):
                (wrapper / name).symlink_to(shutil.which(name))
            env["PATH"] = str(wrapper)
        else:
            env["PATH"] = str(wrapper) + os.pathsep + env["PATH"]
    return env


results = {"network_smoke": args.network_smoke, "cases": [], "neovim": command(["nvim", "--version"]).stdout.splitlines()[0]}


def run(profile, name, mode="normal", full=True, custom=None, expected_error=None):
    env = environment(profile, mode)
    output = profile / (name + ".json")
    env["FOUNDATION_REPORT"] = str(output)
    if full:
        action = "dofile(vim.fn.stdpath('config') .. '/tests/foundation.lua')"
    else:
        action = custom or "vim.fn.writefile({vim.json.encode({leader=vim.g.mapleader, mapping=vim.fn.maparg(' sv','n'), manager=vim.fn.exists(':Lazy'), messages=vim.fn.execute('messages')})},vim.env.FOUNDATION_REPORT)"
    proc = command([str(profile / "scripts/nvim-dev"), "--headless", "-i", "NONE", "+lua " + action, "+qa!"], env, check=False)
    log = proc.stdout + proc.stderr
    (profile / (name + ".log")).write_text(log)
    if expected_error:
        assert expected_error in log, log
        report = {"expected_error": expected_error, "error_observed": True}
    else:
        assert proc.returncode == 0 and output.exists(), log
        report = json.loads(output.read_text())
        if full:
            assert report["ok"], report
        else:
            assert report["leader"] == " " and report["mapping"] and report["manager"] == 0, report
    report["case"] = name
    report["network_attempts"] = (profile / "blocked-git.log").read_text().splitlines()
    if mode in ("offline", "minimal") and full:
        assert not report["network_attempts"], report
    results["cases"].append(report)
    print(name, "passed", flush=True)


primary = checkout("primary")
run(primary, "fresh-bootstrap")
lock = json.loads(original_lock)
for name, pin in lock.items():
    path = primary / ".profile/data/nvim-dev/lazy" / name
    assert command([real_git, "-C", str(path), "rev-parse", "HEAD"]).stdout.strip() == pin["commit"]
run(primary, "second-startup-offline", "offline")
run(primary, "missing-optional-tools", "minimal")
if not args.network_smoke:
    missing = checkout("offline-fresh")
    run(missing, "bootstrap-offline-core-survives", "offline", full=False)
    assert not (missing / ".profile/data/nvim-dev/lazy/lazy.nvim").exists()
    assert not list((missing / ".profile/data/nvim-dev/lazy").glob("*.bootstrap-*"))
    no_git = checkout("no-git")
    run(no_git, "git-failure-core-survives", "no-git", full=False)
    invalid = checkout("invalid-lock")
    (invalid / "lazy-lock.json").write_text("{}")
    run(invalid, "invalid-manager-lock-core-survives", full=False)
    invalid_schema = checkout("invalid-lock-schema")
    (invalid_schema / "lazy-lock.json").write_text("42")
    run(invalid_schema, "invalid-lock-schema-core-survives", full=False)
    escaped = checkout("escaped-profile")
    (escaped / ".profile").mkdir()
    outside = work / "sentinel"
    outside.mkdir()
    (escaped / ".profile/data").symlink_to(outside, target_is_directory=True)
    run(escaped, "symlinked-data-rejected", full=False, expected_error="Profile path leaves this checkout")
    assert not list(outside.iterdir()), "launcher wrote into rejected profile"
    escaped_plugin = checkout("escaped-plugin")
    plugins = escaped_plugin / ".profile/data/nvim-dev/lazy"
    plugins.mkdir(parents=True)
    (plugins / "onedark.nvim").symlink_to(outside, target_is_directory=True)
    run(escaped_plugin, "symlinked-plugin-rejected", full=False, expected_error="plugin directory escapes the checkout")
    assert not list(outside.iterdir())

assert snapshot() == before, "Live configuration changed"
assert (repo / "lazy-lock.json").read_bytes() == original_lock, "Tests changed the candidate lock"
results.update(live_config_unchanged=True, candidate_lock_unchanged=True)
target = repo / "docs" / ("foundation-network-results.json" if args.network_smoke else "foundation-test-results.json")
target.write_text(json.dumps(results, indent=2) + "\n")
print("Results:", target)
