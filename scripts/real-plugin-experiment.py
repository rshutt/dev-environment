#!/usr/bin/env python3
"""Fresh network install + offline startup of one pinned real plugin per manager."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

repo = Path(__file__).resolve().parents[1]
base = repo / ".audit-work" / "real-plugin"
base.mkdir(parents=True, exist_ok=True)
work = Path(tempfile.mkdtemp(prefix="run-", dir=base))
manager = repo / ".audit-work/bootstrap/lazy.nvim"
assert manager.is_dir(), "Bootstrap the separate manager checkout first"
pin = next(p["commit"] for p in json.loads((repo / "docs/plugin-inventory.json").read_text()) if p["plugin"] == "nvim-surround")
wrapper = work / "offline-bin"
wrapper.mkdir()
(wrapper / "git").write_text('#!/bin/sh\nfor arg in "$@"; do\ncase "$arg" in clone|fetch|pull|ls-remote)\nprintf "%s\\n" "$*" >> "$AUDIT_NETWORK_LOG"; exit 88;; esac\ndone\nexec "' + shutil.which('git') + '" "$@"\n')
(wrapper / "git").chmod(0o755)
lua = work / "real.lua"
lua.write_text(r'''
local c = vim.json.decode(vim.env.AUDIT_REAL_CONFIG)
local report = {manager=c.manager, phase=c.phase, errors={}}
vim.notify = function(message, level)
  if level and level >= vim.log.levels.ERROR then table.insert(report.errors,tostring(message)) end
end
local ok, err = xpcall(function()
  local src = 'https://github.com/kylechui/nvim-surround.git'
  if c.manager == 'pack' then
    vim.pack.add({{src=src, name='nvim-surround', version=c.pin}}, {confirm=false, load=true})
    require('nvim-surround').setup({})
  else
    vim.o.loadplugins = true
    vim.opt.rtp:prepend(c.manager_path)
    require('lazy').setup({{url=src,name='nvim-surround',commit=c.pin,lazy=false,config=true}}, {
      root=c.profile .. '/plugins',lockfile=c.profile .. '/lazy-lock.json',local_spec=false,
      install={missing=true,colorscheme={}},checker={enabled=false},change_detection={enabled=false},
      pkg={enabled=false},rocks={enabled=false},performance={rtp={reset=false}},
    })
  end
  report.ys_mapping = vim.fn.maparg('ys','n')
  assert(report.ys_mapping ~= '', 'surround default mappings missing')
  report.plugin_path = c.manager == 'pack' and vim.fn.stdpath('data') .. '/site/pack/core/opt/nvim-surround' or c.profile .. '/plugins/nvim-surround'
  report.checkout=vim.system({'git','-C',report.plugin_path,'rev-parse','HEAD'},{text=true}):wait().stdout:gsub('%s+$','')
  assert(report.checkout == c.pin,'pin mismatch')
  assert(require('nvim-surround').setup, 'setup missing')
end,debug.traceback)
if not ok then report.fatal=err end
vim.fn.writefile({vim.json.encode(report)}, c.output)
''')
reports=[]
for name in ("pack", "lazy"):
    profile = work / name
    env = os.environ.copy()
    for kind in ("config", "data", "state", "cache"):
        path=profile/kind
        path.mkdir(parents=True,exist_ok=True)
        env[f"XDG_{kind.upper()}_HOME"]=str(path)
    env["NVIM_APPNAME"]="nvim-dev"
    for phase in ("fresh-network", "offline-second"):
        blocked=profile/'blocked.log'
        blocked.write_text('')
        env['AUDIT_NETWORK_LOG']=str(blocked)
        if phase == 'offline-second': env['PATH']=str(wrapper)+os.pathsep+env['PATH']
        output=profile/(phase+'.json')
        env['AUDIT_REAL_CONFIG']=json.dumps(dict(manager=name,phase=phase,pin=pin,manager_path=str(manager),profile=str(profile),output=str(output)))
        proc=subprocess.run(['nvim','--headless','-u','NONE','-i','NONE','-l',str(lua)],cwd=repo,env=env,capture_output=True,text=True,timeout=45)
        (profile/(phase+'.log')).write_text(proc.stdout+proc.stderr)
        report=json.loads(output.read_text())
        report['network_attempts']=blocked.read_text().splitlines()
        reports.append(report)
        (repo/'docs/real-plugin-results.json').write_text(json.dumps(reports,indent=2)+'\n')
        if proc.returncode or report.get('fatal') or report['errors'] or report['network_attempts']:
            raise RuntimeError(report)
        print(name,phase,'pinned checkout and default mappings verified',flush=True)
