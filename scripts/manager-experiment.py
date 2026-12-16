#!/usr/bin/env python3
"""Disposable manager comparison. Does not load or write the daily profile.

Local fixtures remove network variability. Every run gets a new directory.
Use --manager-source to select a separately bootstrapped lazy.nvim checkout.
"""
import argparse
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

REPO = Path(__file__).resolve().parents[1]


def validate(results):
    cases = {(r['manager'], r['case']): r for r in results['cases']}
    for name in ('pack', 'lazy'):
        for label in ('fresh', 'offline-second', 'command', 'key', 'update', 'restore', 'after-restore', 'fresh-from-lock'):
            r = cases[name, label]
            version = 2 if label == 'update' else 1
            assert not r.get('fatal') and r['returncode'] == 0, (name, label, r)
            assert not r['errors'] and not r['build_errors'], (name, label, r)
            assert r['before_load'] == dict(dependency=0, consumer=0), (name, label)
            assert r['after_load'] == dict(dependency=1, consumer=1, version=version), (name, label)
            assert r['after_repeat'] == dict(dependency=1, consumer=1), (name, label)
            assert r['checkout'] == results['fixture_revisions']['audit-consumer'][version-1]
            assert r['native_output'].strip() == str(version)
            if label in ('offline-second', 'command', 'key', 'after-restore') or (label == 'restore' and name == 'pack'):
                assert not r['network_attempts'], (name, label)
        for label in ('missing-make', 'missing-compiler', 'fail'):
            r = cases[name, label]
            assert not r.get('fatal') and r['startup_usable'] and r['build_errors'], (name, label)
            assert not r['native_available'] and r['after_load']['consumer'] == 1
        missing = cases[name, 'missing-object-offline']
        assert missing['network_attempts'] and missing.get('checkout') is None
        assert missing.get('fatal') or missing['errors']
        absent = cases[name, 'absent-revision-offline']
        # A failed restore must never be reported as reaching an unavailable object.
        # The native API can leave the prior checkout without a top-level Lua error.
        assert absent['checkout'] == results['fixture_revisions']['audit-consumer'][0], absent
        off = cases[name, 'restore-offline']
        if name == 'pack':
            assert off['checkout'] == results['fixture_revisions']['audit-consumer'][0]
            assert not off['network_attempts']
        else:
            assert off['network_attempts']
    print(f"Validated {len(cases)} manager cases, including expected failure paths")


parser = argparse.ArgumentParser()
parser.add_argument("--manager-source", type=Path,
                    default=Path.home() / ".local/share/nvim/lazy/lazy.nvim")
parser.add_argument('--verify-results', action='store_true')
args = parser.parse_args()
if args.verify_results:
    validate(json.loads((REPO / 'docs/manager-experiment-results.json').read_text()))
    raise SystemExit(0)
args.manager_source = args.manager_source.resolve()
base = REPO / ".audit-work" / "manager"
base.mkdir(parents=True, exist_ok=True)
run = Path(tempfile.mkdtemp(prefix="run-", dir=base))


def command(argv, cwd=run, env=None, check=True):
    process = subprocess.run(argv, cwd=cwd, env=env, text=True, capture_output=True, timeout=45)
    if check and process.returncode:
        raise RuntimeError(f"{argv}: {process.stdout}\n{process.stderr}")
    return process


def git(path, *argv):
    return command(["git", "-C", str(path), *argv]).stdout.strip()


fixtures = run / "fixtures"
fixtures.mkdir()
revisions = {}
for name in ("audit-dependency", "audit-consumer"):
    path = fixtures / name
    path.mkdir()
    git(path, "init", "-b", "main")
    git(path, "config", "user.email", "audit@example.invalid")
    git(path, "config", "user.name", "Manager experiment")
    (path / "plugin").mkdir()
    revisions[name] = []
    for version in (1, 2):
        before = "" if name == "audit-dependency" else "assert(vim.g.audit_dependency == 1, 'dependency order')\n"
        marker = "dependency" if name == "audit-dependency" else "consumer"
        (path / "plugin" / "audit.lua").write_text(
            before + f"vim.g.audit_{marker} = (vim.g.audit_{marker} or 0) + 1\n"
            + f"vim.g.audit_{marker}_version = {version}\n")
        if name == "audit-consumer":
            (path / "native.c").write_text(f'#include <stdio.h>\nint main(void) {{ puts("{version}"); }}\n')
            (path / "Makefile").write_text("all:\n\t$(CC) native.c -o native-audit\n")
        git(path, "add", ".")
        git(path, "commit", "-m", f"fixture revision {version}")
        revisions[name].append(git(path, "rev-parse", "HEAD"))

manager = run / "lazy.nvim"
command(["git", "clone", "--local", "--no-hardlinks", str(args.manager_source), str(manager)])
manager_commit = git(manager, "rev-parse", "HEAD")
wrapper = run / "offline-bin"
wrapper.mkdir()
real_git = shutil.which("git")
(wrapper / "git").write_text(
    '#!/bin/sh\nfor arg in "$@"; do\n'
    'case "$arg" in clone|fetch|pull|ls-remote)\n'
    'printf "%s\\n" "$*" >> "$AUDIT_NETWORK_LOG"; printf "Blocked Git network operation\\n" >&2; exit 88;; esac\ndone\n'
    f'exec "{real_git}" "$@"\n')
(wrapper / "git").chmod(0o755)
results = {"run_directory": str(run.relative_to(REPO)), "neovim": command(["nvim", "--version"]).stdout.splitlines()[0],
           "git": command(["git", "--version"]).stdout.strip(), "lazy_commit": manager_commit,
           "fixture_revisions": revisions, "cases": []}

LUA = r'''
local cfg = vim.json.decode(table.concat(vim.fn.readfile(vim.env.AUDIT_CASE_CONFIG), "\n"))
local report = { errors = {}, build_errors = {}, builds = 0 }
vim.notify = function(msg, level)
  if level and level >= vim.log.levels.ERROR then table.insert(report.errors, tostring(msg)) end
end
for _, kind in ipairs({"config", "data", "state", "cache"}) do
  assert(vim.fn.stdpath(kind):sub(1, #cfg.profile) == cfg.profile, 'profile escaped: ' .. kind)
end
vim.g.mapleader = " "
local function build(path)
  report.builds = report.builds + 1
  local cmd = cfg.build_mode == "missing-make" and { "audit-missing-make" }
    or cfg.build_mode == "missing-compiler" and { "make", "CC=audit-missing-compiler" }
    or cfg.build_mode == "fail" and { "make", "no-such-target" } or { "make" }
  local ok, proc = pcall(function() return vim.system(cmd, { cwd = path, text = true }):wait() end)
  if not ok or proc.code ~= 0 then
    table.insert(report.build_errors, ok and (proc.stderr or "build failed") or tostring(proc))
    return false
  end
  return true
end
local function spec(name)
  return { name = name, src = 'file://' .. cfg.fixtures .. '/' .. name, version = cfg.revisions[name][cfg.version] }
end
local dep, consumer = spec('audit-dependency'), spec('audit-consumer')
local loaded = false
local function load_pack()
  if loaded then return end
  loaded = true
  vim.pack.add({dep, consumer}, { confirm = false, load = true })
end
local function setup()
  if cfg.manager == 'pack' then
    vim.api.nvim_create_autocmd('PackChanged', { callback = function(ev)
      if ev.data.spec.name == consumer.name and ev.data.kind ~= 'delete' then build(ev.data.path) end
    end })
    -- A no-op custom loader keeps scripts off runtimepath until the trigger.
    -- load=false alone would expose them to normal startup's plugin sourcing.
    vim.pack.add({dep, consumer}, { confirm = false, load = function() end })
    load_pack = function()
      if loaded then return end
      loaded = true
      vim.cmd.packadd(dep.name)
      vim.cmd.packadd(consumer.name)
    end
    vim.api.nvim_create_autocmd('User', { pattern = 'AuditLoad', once = true, callback = load_pack })
    vim.api.nvim_create_user_command('AuditLoad', load_pack, {})
    vim.keymap.set('n', '<leader>zz', load_pack)
    if cfg.operation == 'update' or cfg.operation == 'restore' then
      vim.pack.update(nil, { force = true, offline = true,
        target = cfg.operation == 'restore' and 'lockfile' or 'version' })
    end
  else
    vim.o.loadplugins = true -- -u NONE disables this; enable only for our fixture loader.
    vim.opt.rtp:prepend(cfg.manager_path)
    require('lazy').setup({
      { name = consumer.name, url = consumer.src, commit = consumer.version,
        event = { 'User AuditLoad' }, cmd = 'AuditLoad', keys = { {'<leader>zz', '<cmd>AuditLoad<cr>'} },
        dependencies = { {name = dep.name, url = dep.src, commit = dep.version} },
        build = function(plugin) build(plugin.dir) end,
        config = function() vim.api.nvim_create_user_command('AuditLoad', function() end, {}) end,
      },
    }, {
      root = cfg.profile .. '/plugins', lockfile = cfg.profile .. '/lazy-lock.json',
      defaults = { lazy = true }, local_spec = false,
      install = { missing = true, colorscheme = {} },
      checker = { enabled = false }, change_detection = { enabled = false },
      rocks = { enabled = false }, pkg = { enabled = false },
      performance = { rtp = { reset = false } }, git = { filter = false },
    })
    if cfg.operation == 'update' then require('lazy').update({wait = true, show = false}) end
    if cfg.operation == 'restore' then require('lazy').restore({wait = true, show = false}) end
  end
  report.before_load = { dependency = vim.g.audit_dependency or 0, consumer = vim.g.audit_consumer or 0 }
  if cfg.trigger == 'event' then vim.api.nvim_exec_autocmds('User', { pattern = 'AuditLoad' }) end
  if cfg.trigger == 'command' then vim.cmd.AuditLoad() end
  if cfg.trigger == 'key' then
    vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(' zz', true, false, true), 'xt', false)
  end
  report.after_load = { dependency = vim.g.audit_dependency or 0, consumer = vim.g.audit_consumer or 0,
    version = vim.g.audit_consumer_version or 0 }
  -- Repeated triggers must not source plugin scripts twice.
  vim.cmd.AuditLoad()
  vim.api.nvim_exec_autocmds('User', { pattern = 'AuditLoad' })
  report.after_repeat = { dependency = vim.g.audit_dependency or 0, consumer = vim.g.audit_consumer or 0 }
  local path = cfg.manager == 'pack' and vim.fn.stdpath('data') .. '/site/pack/core/opt/' .. consumer.name
    or cfg.profile .. '/plugins/' .. consumer.name
  report.plugin_path = path
  local binary = path .. '/native-audit'
  report.native_available = vim.fn.executable(binary) == 1
  if report.native_available then report.native_output = vim.system({binary}, {text=true}):wait().stdout end
  report.startup_usable = (1 + 1 == 2) and vim.api.nvim_buf_is_valid(0)
end
local ok, err = xpcall(setup, debug.traceback)
if not ok then report.fatal = err end
if cfg.manager == 'lazy' and package.loaded['lazy.core.config'] then
  report.task_errors = {}
  for name, plugin in pairs(require('lazy.core.config').plugins) do
    for _, task in ipairs(plugin._.tasks or {}) do
      if task:has_errors() then table.insert(report.task_errors, {plugin=name, task=task.name, error=task:output()}) end
    end
  end
end
vim.fn.writefile({vim.json.encode(report)}, cfg.output)
'''
script = run / "case.lua"
script.write_text(LUA)


def case(manager_name, label, profile, version=1, operation="startup", trigger="event", offline=False, build_mode="ok"):
    profile.mkdir(parents=True, exist_ok=True)
    env = os.environ.copy()
    for kind in ("config", "data", "state", "cache"):
        path = profile / kind
        path.mkdir(exist_ok=True)
        env[f"XDG_{kind.upper()}_HOME"] = str(path)
    network_log = profile / "blocked-network.log"
    network_log.write_text("")
    env.update(NVIM_APPNAME="nvim-dev", AUDIT_NETWORK_LOG=str(network_log))
    if offline:
        env["PATH"] = str(wrapper) + os.pathsep + env["PATH"]
    output = profile / f"{label}.json"
    config = dict(profile=str(profile), fixtures=str(fixtures), revisions=revisions, version=version,
                  operation=operation, trigger=trigger, manager=manager_name, manager_path=str(manager),
                  output=str(output), build_mode=build_mode)
    config_file = profile / "case-config.json"
    config_file.write_text(json.dumps(config))
    env["AUDIT_CASE_CONFIG"] = str(config_file)
    process = command(["nvim", "--headless", "-u", "NONE", "-i", "NONE", "-l", str(script)], env=env, check=False)
    (profile / f"{label}.log").write_text(process.stdout + process.stderr)
    report = json.loads(output.read_text()) if output.exists() else {"fatal": "missing report"}
    report.update(manager=manager_name, case=label, returncode=process.returncode,
                  network_attempts=network_log.read_text().splitlines() if network_log.exists() else [])
    report['operation_errors'] = [line for line in (process.stdout + process.stderr).splitlines()
                                  if any(token in line.lower() for token in ('fatal:', 'error:', 'blocked git'))]
    if "plugin_path" in report:
        checkout = command(["git", "-C", report["plugin_path"], "rev-parse", "HEAD"], check=False)
        report["checkout"] = checkout.stdout.strip() if checkout.returncode == 0 else None
    results["cases"].append(report)
    (REPO / "docs/manager-experiment-results.json").write_text(json.dumps(results, indent=2) + "\n")
    print(manager_name, label, "FATAL" if report.get("fatal") else report.get("after_load"), flush=True)
    return report


for name in ("pack", "lazy"):
    profile = run / name
    case(name, "fresh", profile)
    lock = profile / ("config/nvim-dev/nvim-pack-lock.json" if name == "pack" else "lazy-lock.json")
    if not lock.exists():
        raise RuntimeError(f"Missing {lock}; inspect reports in {profile}")
    saved_lock = lock.read_bytes()
    case(name, "offline-second", profile, offline=True)
    case(name, "command", profile, trigger="command", offline=True)
    case(name, "key", profile, trigger="key", offline=True)
    case(name, "update", profile, version=2, operation="update", offline=name == "pack")
    # Restore the lock through the manager, then use a new process to inspect loaded behavior.
    lock.write_bytes(saved_lock)
    case(name, "restore-offline", profile, operation="restore", offline=True)
    lock.write_bytes(saved_lock)
    case(name, "restore", profile, operation="restore", offline=name == 'pack')
    case(name, "after-restore", profile, offline=True)
    absent_lock = json.loads(saved_lock)
    if name == 'pack': absent_lock['plugins']['audit-consumer']['rev'] = '0' * 40
    else: absent_lock['audit-consumer']['commit'] = '0' * 40
    lock.write_text(json.dumps(absent_lock))
    case(name, "absent-revision-offline", profile, operation='restore', offline=True)
    lock.write_bytes(saved_lock)
    # A fresh profile with the saved lock must restore both pinned revisions.
    fresh = run / f"{name}-locked-fresh"
    new_lock = fresh / lock.relative_to(profile)
    new_lock.parent.mkdir(parents=True, exist_ok=True)
    new_lock.write_bytes(saved_lock)
    case(name, "fresh-from-lock", fresh)
    for failure in ("missing-make", "missing-compiler", "fail"):
        case(name, failure, run / f"{name}-{failure}", build_mode=failure)
    # Missing pinned object cannot be restored without access to a source containing it.
    missing = run / f"{name}-missing-object"
    missing_lock = missing / lock.relative_to(profile)
    missing_lock.parent.mkdir(parents=True, exist_ok=True)
    missing_lock.write_bytes(saved_lock.replace(revisions['audit-consumer'][0].encode(), b'0' * 40))
    case(name, "missing-object-offline", missing, offline=True)

result_path = REPO / "docs/manager-experiment-results.json"
result_path.write_text(json.dumps(results, indent=2) + "\n")
print("Reports:", result_path)
validate(results)
