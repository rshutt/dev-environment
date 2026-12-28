#!/usr/bin/env python3
"""Reproduce source-audit risks using copied code and disposable buffers."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

repo = Path(__file__).resolve().parents[1]
base = repo / ".audit-work" / "targeted"
base.mkdir(parents=True, exist_ok=True)
work = Path(tempfile.mkdtemp(prefix="run-", dir=base))
live = Path.home() / ".config/nvim"
plugins = Path.home() / ".local/share/nvim/lazy"
shutil.copytree(plugins / "conform.nvim", work / "conform.nvim", ignore=shutil.ignore_patterns(".git"))
shutil.copy2(live / "lua/randall/plugins/formatting.lua", work / "formatting.lua")
shutil.copy2(live / "lua/randall/core/autocmd.lua", work / "autocmd.lua")
env = os.environ.copy()
for kind in ("config", "data", "state", "cache"):
    env[f"XDG_{kind.upper()}_HOME"] = str(work / kind)
    (work / kind).mkdir()
env.update(NVIM_APPNAME="nvim-dev", AUDIT_TARGET_WORK=str(work))
lua = work / "checks.lua"
lua.write_text(r'''
local work = vim.env.AUDIT_TARGET_WORK
vim.opt.rtp:prepend(work .. '/conform.nvim')
local report = { filetypes = {}, formatting = {} }
for _, name in ipairs({'test.sh', 'test.bash', 'test.zsh', 'Chart.yaml', 'values.yaml', 'templates/deployment.yaml'}) do
  report.filetypes[name] = vim.filetype.match({filename = name}) or '<none>'
end
local conform = require('conform')
local setup = conform.setup
local filter_calls = 0
conform.setup = function(opts)
  local filter = opts.format_on_save.filter
  opts.format_on_save.filter = function(...)
    filter_calls = filter_calls + 1
    return filter(...)
  end
  return setup(opts)
end
local spec = dofile(work .. '/formatting.lua')
spec.config()
-- Override only the executable implementation, retaining the live filetype/save policy.
conform.formatters.prettier = {
  format = function(_, _, lines, cb)
    local changed = vim.deepcopy(lines)
    table.insert(changed, '# audit formatter ran')
    cb(nil, changed)
  end,
}
for _, rel in ipairs({'charts/demo/templates/deploy.yaml', 'chart-root/templates/deploy.yaml', 'plain.yaml'}) do
  local path = work .. '/fixtures/' .. rel
  vim.fn.mkdir(vim.fn.fnamemodify(path, ':h'), 'p')
  vim.fn.writefile({'value: {{ .Values.name }}'}, path)
  vim.cmd.edit(vim.fn.fnameescape(path))
  -- -u NONE has no normal filetype startup; emulate normal filename detection before save.
  if vim.bo.filetype == '' then vim.bo.filetype = vim.filetype.match({filename=path,buf=0}) or 'yaml' end
  local ft = vim.bo.filetype
  local before = filter_calls
  vim.cmd.write()
  table.insert(report.formatting, { fixture=rel, filetype=ft, filter_calls=filter_calls-before,
    content=vim.fn.readfile(path) })
end
-- Even a filename matching the existing guard does not stop a configured CLI formatter.
vim.bo.filetype = 'yaml'
vim.api.nvim_buf_set_name(0, work .. '/fixtures/charts/demo/templates/forced-yaml.yaml')
local before = filter_calls
conform.format({lsp_fallback=true, filter=function() filter_calls=filter_calls+1; return false end})
report.cli_filter_is_not_skip = { filter_calls=filter_calls-before, content=vim.api.nvim_buf_get_lines(0,0,-1,true) }
report.conform_lsp_fallback_compatibility = 'present in copied pinned source; no real LSP client exercised'
local deprecations = {}
local deprecate = vim.deprecate
vim.deprecate = function(name, alternative, ...)
  table.insert(deprecations, {name=name, alternative=alternative})
  return deprecate(name, alternative, ...)
end
dofile(work .. '/autocmd.lua')
vim.cmd('normal! yy')
report.yank = { old_callback_deprecations = vim.deepcopy(deprecations), native_available=type(vim.hl.hl_op)=='function' }
vim.api.nvim_clear_autocmds({group='kickstart-highlight-yank'})
vim.api.nvim_create_autocmd('TextYankPost', {callback=function() vim.hl.hl_op() end})
deprecations = {}
vim.cmd('normal! yy')
report.yank.native_callback_deprecations = deprecations
vim.deprecate = deprecate
vim.fn.writefile({vim.json.encode(report)}, work .. '/report.json')
''')
process = subprocess.run(["nvim", "--headless", "-u", "NONE", "-i", "NONE", "-l", str(lua)],
                         cwd=repo, env=env, text=True, capture_output=True, timeout=30)
(work / "output.log").write_text(process.stdout + process.stderr)
if process.returncode:
    raise RuntimeError(process.stderr)
report = json.loads((work / "report.json").read_text())
assert report["filetypes"]["test.sh"] == "sh"
outside = next(r for r in report["formatting"] if r["fixture"].startswith("chart-root"))
assert outside["filetype"] == "yaml" and "# audit formatter ran" in outside["content"]
assert outside["filter_calls"] == 0
assert report["cli_filter_is_not_skip"]["filter_calls"] == 0
assert report["cli_filter_is_not_skip"]["content"][-1] == "# audit formatter ran"
assert report['yank']['native_available'] and not report['yank']['native_callback_deprecations']
(repo / "docs/targeted-check-results.json").write_text(json.dumps(report, indent=2) + "\n")
print(json.dumps(report, indent=2))
