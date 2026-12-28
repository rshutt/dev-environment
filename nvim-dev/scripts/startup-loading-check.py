#!/usr/bin/env python3
"""Check true init.lua startup, including the pack.add(load=false) trap."""
import json
import os
from pathlib import Path
import subprocess
import tempfile

repo=Path(__file__).resolve().parents[1]
previous=json.loads((repo/'docs/manager-experiment-results.json').read_text())
source=repo/previous['run_directory']
work=Path(tempfile.mkdtemp(prefix='startup-',dir=repo/'.audit-work/manager'))
reports=[]
for name in ('pack-custom-loader','pack-load-false','lazy'):
    profile=work/name
    env=os.environ.copy()
    for kind in ('config','data','state','cache'):
        path=profile/kind
        path.mkdir(parents=True,exist_ok=True)
        env[f'XDG_{kind.upper()}_HOME']=str(path)
    init=profile/'init.lua'
    after=profile/'after-startup.lua'
    config=dict(manager=name,profile=str(profile),manager_path=str(source/'lazy.nvim'),fixtures=str(source/'fixtures'),
                revisions=previous['fixture_revisions'],output=str(profile/'report.json'))
    env.update(NVIM_APPNAME='nvim-dev',AUDIT_STARTUP_CONFIG=json.dumps(config),AUDIT_AFTER_STARTUP=str(after))
    init.write_text(r'''
local c=vim.json.decode(vim.env.AUDIT_STARTUP_CONFIG)
local function pack_spec(name) return {name=name,src='file://'..c.fixtures..'/'..name,version=c.revisions[name][1]} end
local dep,consumer=pack_spec('audit-dependency'),pack_spec('audit-consumer')
if c.manager:match('^pack') then
  vim.pack.add({dep,consumer},{confirm=false,load=c.manager=='pack-load-false' and false or function() end})
  local loaded=false
  vim.api.nvim_create_autocmd('User',{pattern='AuditStartupTrigger',callback=function()
    if loaded then return end
    loaded=true
    vim.cmd.packadd(dep.name)
    vim.cmd.packadd(consumer.name)
  end})
else
  vim.opt.rtp:prepend(c.manager_path)
  require('lazy').setup({{name=consumer.name,url=consumer.src,commit=consumer.version,event='User AuditStartupTrigger',
    dependencies={{name=dep.name,url=dep.src,commit=dep.version}}}}, {
    root=c.profile..'/plugins',lockfile=c.profile..'/lazy-lock.json',local_spec=false,
    install={missing=true,colorscheme={}},checker={enabled=false},change_detection={enabled=false},
    pkg={enabled=false},rocks={enabled=false},git={filter=false},performance={rtp={reset=false}},
  })
end
''')
    # Lua's `a and false or fn` cannot select false: set it explicitly for this counterexample.
    if name=='pack-load-false':
        init.write_text(init.read_text().replace("c.manager=='pack-load-false' and false or function() end",'false'))
    after.write_text(r'''
local c=vim.json.decode(vim.env.AUDIT_STARTUP_CONFIG)
local report={manager=c.manager,before={dependency=vim.g.audit_dependency or 0,consumer=vim.g.audit_consumer or 0}}
if c.manager~='pack-load-false' then vim.api.nvim_exec_autocmds('User',{pattern='AuditStartupTrigger'}) end
report.after={dependency=vim.g.audit_dependency or 0,consumer=vim.g.audit_consumer or 0}
vim.fn.writefile({vim.json.encode(report)},c.output)
''')
    proc=subprocess.run(['nvim','--headless','-u',str(init),'-i','NONE','+lua dofile(assert(vim.env.AUDIT_AFTER_STARTUP))','+qa!'],
                        cwd=repo,env=env,capture_output=True,text=True,timeout=30)
    (profile/'startup.log').write_text(proc.stdout+proc.stderr)
    assert proc.returncode==0,proc.stderr
    report=json.loads((profile/'report.json').read_text())
    reports.append(report)
    report['dependency_order_error']='dependency order' in proc.stderr
    if name=='pack-load-false':assert any(report['before'].values()),report
    else:assert report['before']==dict(dependency=0,consumer=0),report
    if name!='pack-load-false':assert report['after']==dict(dependency=1,consumer=1),report
    print(name,report['before'],'->',report['after'])
(repo/'docs/startup-loading-results.json').write_text(json.dumps(reports,indent=2)+'\n')
