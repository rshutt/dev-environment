#!/usr/bin/env python3
"""Build pinned fzf source copies; check native load and absent-binary fallback."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

repo=Path(__file__).resolve().parents[1]
base=repo/'.audit-work/fzf'
base.mkdir(parents=True,exist_ok=True)
work=Path(tempfile.mkdtemp(prefix='run-',dir=base))
installed=Path.home()/'.local/share/nvim/lazy'
for name in ('telescope.nvim','plenary.nvim','telescope-fzf-native.nvim'):
    shutil.copytree(installed/name,work/name,ignore=shutil.ignore_patterns('.git','build','*.so','*.dll','*.dylib'))
build=subprocess.run(['make'],cwd=work/'telescope-fzf-native.nvim',capture_output=True,text=True,timeout=45)
(work/'build.log').write_text(build.stdout+build.stderr)
assert build.returncode == 0, build.stderr
env=os.environ.copy()
for kind in ('config','data','state','cache'):
    path=work/kind
    path.mkdir()
    env[f'XDG_{kind.upper()}_HOME']=str(path)
env.update(NVIM_APPNAME='nvim-dev',AUDIT_FZF_WORK=str(work))
lua=work/'test.lua'
lua.write_text(r'''
local w = vim.env.AUDIT_FZF_WORK
for _, name in ipairs({'plenary.nvim','telescope-fzf-native.nvim','telescope.nvim'}) do vim.opt.rtp:prepend(w .. '/' .. name) end
local telescope = require('telescope')
telescope.setup({})
local ok, err = pcall(telescope.load_extension, 'fzf')
local report = {native_loaded=ok, native_error=not ok and tostring(err) or nil}
-- This is the proposed failure-handling pattern, not the unconditional live setup.
if not ok then
  local sorter = require('telescope.sorters').get_generic_fuzzy_sorter()
  report.lua_fallback_available = sorter ~= nil and type(sorter.scoring_function)=='function'
end
vim.fn.writefile({vim.json.encode(report)},w .. '/' .. vim.env.AUDIT_FZF_CASE .. '.json')
''')
reports={}
for label in ('built','missing-binary'):
    if label == 'missing-binary':
        binaries=list((work/'telescope-fzf-native.nvim/build').glob('*.so'))
        assert binaries, 'native build output absent'
        for binary in binaries: binary.rename(binary.with_suffix('.so.disabled'))
    env['AUDIT_FZF_CASE']=label
    proc=subprocess.run(['nvim','--headless','-u','NONE','-i','NONE','-l',str(lua)],cwd=repo,env=env,capture_output=True,text=True,timeout=20)
    (work/(label+'.log')).write_text(proc.stdout+proc.stderr)
    assert proc.returncode == 0, proc.stderr
    reports[label]=json.loads((work/(label+'.json')).read_text())
assert reports['built']['native_loaded']
assert not reports['missing-binary']['native_loaded'] and reports['missing-binary']['lua_fallback_available']
reports['compiler']=subprocess.run(['cc','--version'],capture_output=True,text=True,check=True).stdout.splitlines()[0]
(repo/'docs/fzf-experiment-results.json').write_text(json.dumps(reports,indent=2)+'\n')
print('Native extension loaded after build; missing-binary path recovered with Lua sorter')
