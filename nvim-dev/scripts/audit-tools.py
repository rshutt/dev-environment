#!/usr/bin/env python3
"""Inspect tool paths and receipts without executing or repairing live tools."""
import json
from pathlib import Path
import re
import shutil

repo = Path(__file__).resolve().parents[1]
live = Path.home() / ".config/nvim"
mason = Path.home() / ".local/share/nvim/mason"
source = (live / "lua/randall/plugins/lsp/mason.lua").read_text()
servers = re.findall(r'^\s*"([a-z_0-9-]+)",?', source.split('ensure_installed = {', 1)[1].split('},', 1)[0], re.M)
definitions = Path.home() / ".local/share/nvim/lazy/nvim-lspconfig/lsp"
names = set("git rg fd make cc tree-sitter tar curl unzip node npm python3 go java tmux lazygit terraform tofu prettier stylua isort black shfmt shellcheck tflint yamllint flake8 ansible-lint pylint eslint_d systemd-language-server".split())
configs = {}
for name in sorted(set(servers)):
    path = definitions / (name + ".lua")
    configs[name] = {"definition_present": path.exists()}
    if path.exists():
        text = path.read_text()
        match = re.search(r'^\s*cmd\s*=\s*\{([^}]+)\}', text, re.S | re.M)
        configs[name]["cmd_declaration"] = match.group(1).strip() if match else "computed or absent; inspect definition"
        if match:
            binary = re.search(r'[\"\x27]([^\"\x27]+)[\"\x27]', match.group(1))
            if binary:
                configs[name]["binary"] = binary.group(1)
                names.add(binary.group(1))
        elif name in ("eslint", "jsonls", "ts_ls", "yamlls"):
            # These pinned definitions compute commands, optionally preferring a project executable.
            binary = {"eslint": "vscode-eslint-language-server", "jsonls": "vscode-json-language-server",
                      "ts_ls": "typescript-language-server", "yamlls": "yaml-language-server"}[name]
            configs[name]["binary"] = binary
            configs[name]["computed_command"] = True
            names.add(binary)
receipts = {}
for path in (mason / "packages").glob("*/mason-receipt.json"):
    data = json.loads(path.read_text())
    receipts[path.parent.name] = {"name": path.parent.name, "primary_source": data.get("primary_source")}
rows = []
for name in sorted(names):
    launcher = mason / "bin" / name
    item = {"command": name, "shell_path": shutil.which(name),
            "mason_launcher_present": launcher.exists() or launcher.is_symlink()}
    if item["mason_launcher_present"]:
        item.update(mason_target=str(launcher.resolve()), target_exists=launcher.exists())
        try:
            with launcher.open("rb") as stream:
                prefix = stream.read(300)
            if prefix.startswith(b"#!"):
                first = prefix.splitlines()[0].decode(errors="replace")
                item["shebang"] = first
                interpreter = first[2:].strip().split()[0]
                if interpreter.startswith("/"):
                    item["interpreter_exists"] = Path(interpreter).exists()
        except OSError as error:
            item["read_error"] = str(error)
    rows.append(item)
data = dict(checked_on="2026-12-14", commands=rows, configured_servers=servers,
            server_definitions=configs, installed_mason_packages=receipts)
(repo / "docs/external-tool-inventory.json").write_text(json.dumps(data, indent=2) + "\n")
lines = ["""# External tools and language-service audit

14 December 2026. Read-only filesystem inspection; no live tool was repaired, reinstalled or started. Shell PATH availability is distinct from the live Neovim PATH, which Mason can augment at startup. A present executable or receipt is not a successful version/run check. `/usr/bin/env` being present does not validate the interpreter it will find.

## Findings

- No tree-sitter CLI on this shell PATH: the supported Tree-sitter rewrite needs an explicit optional setup step, not silent parser downloads on startup.
- LazyGit and eslint_d are absent from both inspected shell PATH and Mason bin. LazyGit may exist in a different terminal environment; that remains unverified.
- Five inspected launchers have missing interpreter targets: isort, yamllint, djlsp, rpm_lsp_server and the legacy systemd-language-server launcher. Cleanly reinstall selected tools inside the isolated candidate; do not copy existing environments. The current systemd_lsp definition instead invokes systemd-lsp, so old launcher presence does not establish the new command is available.
- Mason's LSP list has 34 entries / 33 distinct server IDs; vimls is duplicated. Some provisioned tools are not configured as active lint sources. Every proposed language module should state diagnostics, formatting, installation and root policy separately.
- Preserve formatting on save as requested, respecting project formatter configuration and explicit exclusions. Keep manual formatting under the same eligibility rules. Define tflint once as a diagnostic producer unless complementary behavior is demonstrated. Define the intended roles of Pyright, Ruff and pylint. Review the multiple SQL, Markdown and JavaScript services before enabling them together.

## Executable inventory

| Command | Shell PATH | Mason launcher | Missing shebang interpreter | Notes |
|---|---|---|---|---|
"""]
for r in rows:
    notes = r.get("shebang", "binary or no launcher")
    lines.append(f"| `{r['command']}` | {'present' if r['shell_path'] else 'absent'} | {'present' if r['mason_launcher_present'] else 'absent'} | {'YES' if r.get('interpreter_exists') is False else 'not detected'} | `{notes}` |\n")
lines.append("\n## Configured LSP IDs and pinned definitions\n\nThese are the existing ensure_installed declarations, not a recommendation to enable every server. Cmd data comes from the pinned nvim-lspconfig definitions; after/lsp overrides also apply. Four computed commands may prefer project-local executables. Stylua has a real `--lsp` definition and overlaps Lua formatting policy; it is not an invalid server ID merely because StyLua is commonly used as a formatter.\n\n| ID | Definition present | Declared executable |\n|---|---|---|\n")
for name, info in configs.items():
    lines.append(f"| `{name}` | {info['definition_present']} | `{info.get('binary', 'computed / absent')}` |\n")
lines.append("\n## Reproducibility boundary\n\n[Structured inventory](external-tool-inventory.json) records resolved paths, missing interpreter evidence and installed Mason primary-source package IDs. Package IDs are receipt evidence, not independently verified executable versions. Do not publish private project settings through this audit. Candidate setup should install only selected tools, record their actual versions after isolated execution, and support system/project-managed executables without requiring Mason or admin rights. Linux and WSL2 tool installation remain untested.\n")
(repo / "docs/external-tools.md").write_text("".join(lines))
print(f"Inspected {len(rows)} commands, {len(set(servers))} unique server IDs, {len(receipts)} Mason receipts")
print("Missing interpreters:", [r["command"] for r in rows if r.get("interpreter_exists") is False])
