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
parser.add_argument("--navigation", action="store_true", help="Also exercise explorer, pickers and Git fixtures")
parser.add_argument("--completion", action="store_true", help="Also exercise completion, snippet jumps and local metrics")
parser.add_argument("--syntax", action="store_true", help="Also exercise syntax with missing and copied priority parsers")
parser.add_argument("--languages", action="store_true", help="Also exercise language policy, tool precedence and formatting safeguards")
parser.add_argument("--workflows", action="store_true", help="Also exercise the dashboard, sessions, splits and HTML tag editing")
parser.add_argument("--appearance", action="store_true", help="Also exercise default and plain-font UI rendering")
args = parser.parse_args()
# Keep copied profiles short enough for Neovim's filename-based Lua cache.
if (repo.parent / "terminal/terminal-dev").is_file():
    base = repo.parent / ".profile" / "tests"
else:
    base = repo / ".audit-work" / "foundation"
base.mkdir(parents=True, exist_ok=True)
work = Path(tempfile.mkdtemp(prefix="t-", dir=base))
real_git = shutil.which("git")
assert real_git
fixture_env = os.environ.copy()
for key in list(fixture_env):
    if key.startswith("GIT_"): fixture_env.pop(key, None)
fixture_env.update(GIT_CONFIG_GLOBAL=os.devnull, GIT_CONFIG_NOSYSTEM="1", GIT_EDITOR="true")


def command(argv, env=None, check=True):
    proc = subprocess.run(argv, env=env if env is not None else fixture_env, cwd=repo, text=True, capture_output=True, timeout=90)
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
    for name in json.loads(original_lock):
        candidates = (repo / ".profile/data/nvim-dev/lazy" / name,
                      repo / ".audit-work/bootstrap" / name,
                      Path.home() / ".local/share/nvim/lazy" / name)
        origin = next((path for path in candidates if path.is_dir()), candidates[0])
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
    ignore = repo / ".gitignore"
    if not ignore.exists():
        ignore = repo.parent / ".gitignore"
    shutil.copy2(ignore, path / ".gitignore")
    for folder in ("lua", "tests", "queries"):
        shutil.copytree(repo / folder, path / folder)
    (path / "scripts").mkdir()
    shutil.copy2(repo / "scripts/nvim-dev", path / "scripts/nvim-dev")
    return path


def environment(profile, mode):
    env = os.environ.copy()
    for key in ("TMUX", "TMUX_PANE", "GIT_DIR", "GIT_WORK_TREE", "GIT_INDEX_FILE"):
        env.pop(key, None)
    env["GIT_EDITOR"] = "true"
    # Override global Git configuration only in child processes, never on disk.
    env["GIT_CONFIG_GLOBAL"] = os.devnull
    env["GIT_CONFIG_NOSYSTEM"] = "1"
    for key in list(env):
        if key.startswith("GIT_CONFIG_") and key not in ("GIT_CONFIG_GLOBAL", "GIT_CONFIG_NOSYSTEM"):
            del env[key]
    if not args.network_smoke:
        inventory = {row["plugin"]: row for row in json.loads((repo / "docs/plugin-inventory.json").read_text())}
        env["GIT_CONFIG_COUNT"] = str(len(json.loads(original_lock)))
        for i, name in enumerate(json.loads(original_lock)):
            env[f"GIT_CONFIG_KEY_{i}"] = f"url.file://{sources / name}.insteadOf"
            env[f"GIT_CONFIG_VALUE_{i}"] = {"mason.nvim": "https://github.com/mason-org/mason.nvim.git"}.get(name, inventory[name]["origin"])
    blocked = profile / "blocked-git.log"
    blocked.write_text("")
    env["FOUNDATION_NETWORK_LOG"] = str(blocked)
    if mode in ("offline", "no-git", "minimal", "no-build"):
        wrapper = profile / ("bin-" + mode)
        wrapper.mkdir(exist_ok=True)
        text = "#!/bin/sh\n"
        if mode in ("offline", "minimal"):
            text += 'for arg in "$@"; do\ncase "$arg" in clone|fetch|pull|ls-remote)\nprintf "%s\\n" "$*" >> "$FOUNDATION_NETWORK_LOG"; printf "Git network operation blocked\\n" >&2; exit 88;; esac\ndone\n'
            text += f'exec "{real_git}" "$@"\n'
        elif mode == "no-git":
            text += 'printf "Git deliberately unavailable\\n" >&2\nexit 127\n'
        else:
            text += f'exec "{real_git}" "$@"\n'
        (wrapper / "git").write_text(text)
        (wrapper / "git").chmod(0o755)
        if mode in ("minimal", "no-build"):
            for name in ("nvim", "dirname", "basename", "find", "sh", "cat", "sleep", "env", "true", "uname", "sed", "tr", "grep", "mkdir", "rm", "pwd"):
                if not (wrapper / name).exists():
                    (wrapper / name).symlink_to(shutil.which(name))
            env["PATH"] = str(wrapper)
        else:
            env["PATH"] = str(wrapper) + os.pathsep + env["PATH"]
    return env


results = {"network_smoke": args.network_smoke, "cases": [], "neovim": command(["nvim", "--version"]).stdout.splitlines()[0]}


def git_fixture(profile, name):
    path = profile / ".profile" / "workflow fixture" / name
    path.mkdir(parents=True)
    command([real_git, "init", "-b", "main", str(path)])
    for key, value in (("user.name", "Navigation tests"), ("user.email", "tests@example.invalid")):
        command([real_git, "-C", str(path), "config", key, value])
    (path / "tracked file.txt").write_text("alpha\nold text\nthird\n")
    (path / "search.txt").write_text("# TODO: navigation fixture\nneedle_navigation\n")
    (path / "folder").mkdir()
    (path / "folder/nested.txt").write_text("nested\n")
    (path / ".gitignore").write_text("ignored.txt\n")
    (path / "ignored.txt").write_text("hidden from file picker\n")
    command([real_git, "-C", str(path), "add", "."])
    command([real_git, "-C", str(path), "commit", "-m", "fixture base"])
    (path / "history.txt").write_text("second commit\n")
    command([real_git, "-C", str(path), "add", "history.txt"])
    command([real_git, "-C", str(path), "commit", "-m", "fixture history"])
    (path / "tracked file.txt").write_text("alpha\nnew text\nthird\n")
    return path


def conflict_fixture(profile, name, rebase=False):
    path = profile / ".profile" / ("rebase fixture" if rebase else "merge fixture") / name
    path.mkdir(parents=True)
    command([real_git, "init", "-b", "main", str(path)])
    for key, value in (("user.name", "Git tests"), ("user.email", "tests@example.invalid")):
        command([real_git, "-C", str(path), "config", key, value])
    def git(*argv, check=True): return command([real_git, "-C", str(path), *argv], check=check)
    (path / "conflict.txt").write_text("base\n")
    git("add", "."); git("commit", "-m", "base")
    git("checkout", "-b", "topic")
    (path / "conflict.txt").write_text("theirs\n")
    git("commit", "-am", "topic change")
    git("checkout", "main")
    (path / "conflict.txt").write_text("ours\n")
    git("commit", "-am", "main change")
    if rebase:
        git("checkout", "topic")
        process = git("rebase", "main", check=False)
    else:
        process = git("merge", "topic", check=False)
    assert process.returncode == 1, process.stderr
    return path


def run(profile, name, mode="normal", full=True, custom=None, expected_error=None):
    env = environment(profile, mode)
    output = profile / (name + ".json")
    env["FOUNDATION_REPORT"] = str(output)
    if full:
        action = "dofile(vim.fn.stdpath('config') .. '/tests/foundation.lua')"
        if args.navigation:
            fixture = git_fixture(profile, name)
            env["NAVIGATION_FIXTURE"] = str(fixture)
            env["NAVIGATION_MERGE_FIXTURE"] = str(conflict_fixture(profile, name))
            env["NAVIGATION_REBASE_FIXTURE"] = str(conflict_fixture(profile, name, rebase=True))
            env["NAVIGATION_REPORT"] = str(profile / (name + "-navigation.json"))
            action += "; dofile(vim.fn.stdpath('config') .. '/tests/navigation.lua')"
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
            if args.navigation:
                navigation = json.loads(Path(env["NAVIGATION_REPORT"]).read_text())
                assert navigation["ok"], navigation
                report["navigation"] = navigation
                # Telescope queues mode transitions. Exercise operator-pending
                # Git mappings in a separate editor process with a clean input loop.
                env["NAVIGATION_TEST_PHASE"] = "git"
                env["NAVIGATION_REPORT"] = str(profile / (name + "-git.json"))
                git_proc = command([str(profile / "scripts/nvim-dev"), "--headless", "-i", "NONE",
                                    "+lua dofile(vim.fn.stdpath('config') .. '/tests/navigation.lua')", "+qa!"], env, check=False)
                (profile / (name + "-git.log")).write_text(git_proc.stdout + git_proc.stderr)
                git_report = json.loads(Path(env["NAVIGATION_REPORT"]).read_text())
                assert git_proc.returncode == 0 and git_report["ok"], git_report
                report["git_workflows"] = git_report
        else:
            assert report["leader"] == " " and report["mapping"] and report["manager"] == 0, report
    report["case"] = name
    report["network_attempts"] = (profile / "blocked-git.log").read_text().splitlines()
    if mode in ("offline", "minimal") and full:
        assert not report["network_attempts"], report
    if full and args.completion:
        env["COMPLETION_REPORT"] = str(profile / (name + "-completion.json"))
        completed = command([str(profile / "scripts/nvim-dev"), "--headless", "-i", "NONE",
                             "+lua dofile(vim.fn.stdpath('config') .. '/tests/completion.lua')"], env, check=False)
        (profile / (name + "-completion.log")).write_text(completed.stdout + completed.stderr)
        completion = json.loads(Path(env["COMPLETION_REPORT"]).read_text())
        assert completed.returncode == 0 and completion["ok"], completion
        report["completion"] = completion
    if full and args.syntax:
        syntax_env = environment(profile, "minimal")
        syntax_env["SYNTAX_REPORT"] = str(profile / (name + "-syntax.json"))
        syntax_env["SYNTAX_INSTALLED"] = "1" if (profile / ".profile/data/nvim-dev/site/parser/python.so").exists() else "0"
        syntax_process = command([str(profile / "scripts/nvim-dev"), "--headless", "-i", "NONE",
                                  "+lua dofile(vim.fn.stdpath('config') .. '/tests/syntax.lua')"], syntax_env, check=False)
        (profile / (name + "-syntax.log")).write_text(syntax_process.stdout + syntax_process.stderr)
        syntax = json.loads(Path(syntax_env["SYNTAX_REPORT"]).read_text())
        assert syntax_process.returncode == 0 and syntax["ok"], syntax
        assert not (profile / "blocked-git.log").read_text(), "Syntax startup attempted a Git network operation"
        report["syntax"] = syntax
    if full and args.languages:
        language_env = environment(profile, "minimal")
        language_env["LANGUAGE_POLICY_NAME"] = name
        language_env["LANGUAGE_POLICY_REPORT"] = str(profile / (name + "-language-policy.json"))
        policy_process = command([str(profile / "scripts/nvim-dev"), "--headless", "-i", "NONE",
                                  "+lua dofile(vim.fn.stdpath('config') .. '/tests/language-policy.lua')"], language_env, check=False)
        (profile / (name + "-language-policy.log")).write_text(policy_process.stdout + policy_process.stderr)
        policy = json.loads(Path(language_env["LANGUAGE_POLICY_REPORT"]).read_text())
        assert policy_process.returncode == 0 and policy["ok"], policy
        assert not (profile / "blocked-git.log").read_text(), "Language policy attempted a network operation"
        report["language_policy"] = policy
    results["cases"].append(report)
    print(name, "passed", flush=True)


primary = checkout("primary")
run(primary, "fresh-bootstrap")
if args.syntax or args.workflows:
    source = repo / ".profile/data/nvim-dev/site"
    if args.syntax:
        assert (source / "parser/python.so").exists(), "Run explicit :TSSetup in the candidate before parser integration tests"
    if args.workflows:
        assert (source / "parser/html.so").exists(), "Run :TSSetup html before workflow integration tests"
    # Materialize query symlinks as files, so the copied profile never points
    # back to the candidate's runtime directories.
    shutil.copytree(source, primary / ".profile/data/nvim-dev/site", dirs_exist_ok=True)
lock = json.loads(original_lock)
for name, pin in lock.items():
    path = primary / ".profile/data/nvim-dev/lazy" / name
    assert command([real_git, "-C", str(path), "rev-parse", "HEAD"]).stdout.strip() == pin["commit"]
run(primary, "second-startup-offline", "offline")
run(primary, "missing-optional-tools", "minimal")
if args.workflows:
    workflow_env = environment(primary, "offline")
    workflow_env["WORKFLOW_FIXTURE"] = str(primary / ".profile" / "session fixture")
    workflow_script = primary / "tests/session-window-workflows.lua"
    workflow_env["WORKFLOW_SCRIPT"] = str(workflow_script)
    command([str(primary / "scripts/nvim-dev"), "--headless", "-i", "NONE",
             "--cmd", "lua dofile(vim.env.WORKFLOW_SCRIPT)"], workflow_env)
    assert not (primary / "blocked-git.log").read_text(), "Workflow test attempted a Git network operation"
    results["session_window_workflows"] = "passed"
    print("Dashboard, session, split and HTML workflows passed", flush=True)
if args.appearance:
    for plain_fonts in ("0", "1"):
        appearance_env = environment(primary, "offline")
        appearance_env["DEV_ENV_PLAIN_FONTS"] = plain_fonts
        process = command([str(primary / "scripts/nvim-dev"), "--headless", "-i", "NONE",
                           '+lua dofile(vim.fn.stdpath("config") .. "/tests/appearance.lua")'], appearance_env)
        (primary / ("appearance-" + plain_fonts + ".log")).write_text(process.stdout + process.stderr)
        assert not (primary / "blocked-git.log").read_text(), "Appearance test attempted a Git network operation"
    results["appearance"] = "default and plain-font rendering passed"
    print("Default and plain-font appearance passed", flush=True)
if args.navigation:
    fake_bin = primary / ".profile" / "recording-bin"
    fake_bin.mkdir()
    fake = fake_bin / "lazygit"
    fake.write_text('#!/bin/sh\nif [ "$1" = "-cd" ]; then printf "%s\\n" "$CONFIG_DIR"; exit 0; fi\nprintf "%s\\n" "$CONFIG_DIR" "$@" > "$FAKE_LAZYGIT_TRACE"\n')
    fake.chmod(0o755)
    env = environment(primary, "offline")
    env["PATH"] = str(fake_bin) + os.pathsep + env["PATH"]
    env["NAVIGATION_FIXTURE"] = str(primary / ".profile/workflow fixture/fresh-bootstrap")
    env["NAVIGATION_REPORT"] = str(primary / "lazygit-launch.json")
    env["FAKE_LAZYGIT_TRACE"] = str(primary / ".profile/lazygit-trace.txt")
    proc = command([str(primary / "scripts/nvim-dev"), "--headless", "-i", "NONE",
                    "+lua dofile(vim.fn.stdpath('config') .. '/tests/lazygit-launch.lua')", "+qa!"], env, check=False)
    (primary / "lazygit-launch.log").write_text(proc.stdout + proc.stderr)
    launch = json.loads(Path(env["NAVIGATION_REPORT"]).read_text())
    assert proc.returncode == 0 and launch["ok"], launch
    results["lazygit_recording_executable"] = launch
    print("isolated LazyGit launcher passed", flush=True)
if not args.network_smoke:
    if args.navigation:
        binaries = list((primary / ".profile/data/nvim-dev/lazy/telescope-fzf-native.nvim/build").glob("*.so"))
        if binaries:
            disabled = [(path, path.with_suffix(".so.disabled")) for path in binaries]
            for path, renamed in disabled: path.rename(renamed)
            try:
                run(primary, "missing-native-sorter", "offline")
                assert results["cases"][-1]["navigation"]["native_sorter"] is False
            finally:
                for path, renamed in disabled: renamed.rename(path)
        no_build = checkout("no-native-build")
        run(no_build, "fresh-without-native-build-tools", "no-build")
        assert results["cases"][-1]["navigation"]["native_sorter"] is False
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
if args.completion:
    # Real separate editors append concurrently, then another startup reads
    # the totals. No last-writer-wins counter file or exit hook is involved.
    env = environment(primary, "offline")
    launcher = str(primary / "scripts/nvim-dev")
    writers = [subprocess.Popen([launcher, "--headless", "-i", "NONE",
                "+lua for _=1,25 do assert(require('config.completion_stats').record('buffer')) end", "+qa!"],
                env=env, cwd=repo, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True) for _ in range(2)]
    for writer in writers:
        output, errors = writer.communicate(timeout=30)
        assert writer.returncode == 0, output + errors
    env["COMPLETION_REPORT"] = str(primary / "metrics-persistence.json")
    command([launcher, "--headless", "-i", "NONE",
             "+lua local m=require('config.completion_stats'); vim.fn.writefile({vim.json.encode((m.read()))},vim.env.COMPLETION_REPORT); m.reset()", "+qa!"], env)
    assert json.loads(Path(env["COMPLETION_REPORT"]).read_text())["buffer"] == 50
    results["metrics_across_editors"] = {"writers": 2, "confirmations_per_writer": 25, "persisted_total": 50}
    assert not (primary / "blocked-git.log").read_text(), "Metrics startup attempted network access"
    print("concurrent metrics and persistence passed", flush=True)
assert snapshot() == before, "Live configuration changed"
assert (repo / "lazy-lock.json").read_bytes() == original_lock, "Tests changed the candidate lock"
results.update(live_config_unchanged=True, candidate_lock_unchanged=True)
target = repo / "docs" / ("language-test-results.json" if args.languages else "syntax-test-results.json" if args.syntax else "completion-test-results.json" if args.completion else "navigation-test-results.json" if args.navigation else "foundation-network-results.json" if args.network_smoke else "foundation-test-results.json")
if args.workflows or args.appearance:
    target = work / "workflow-test-results.json"
target.write_text(json.dumps(results, indent=2) + "\n")
print("Results:", target)
