local plain = require("config.appearance").plain_fonts

local M = {}
local host = vim.uv.os_uname()
local function usable(path)
  if vim.fn.executable(path) ~= 1 then return end
  local real = vim.uv.fs_realpath(path) or path
  for _, directory in ipairs({ "~/.config/nvim", "~/.local/share/nvim", "~/.local/state/nvim", "~/.cache/nvim" }) do
    directory = vim.fn.expand(directory)
    if real:sub(1, #directory + 1) == directory .. "/" then return end
  end
  -- The audit found executable Python launchers pointing at removed home
  -- paths. Access permissions alone do not make such a command runnable.
  local fd = vim.uv.fs_open(real, "r", 0)
  if fd then
    local prefix = vim.uv.fs_read(fd, 512, 0) or ""
    vim.uv.fs_close(fd)
    if host.sysname == "Darwin" then
      if prefix:sub(1, 4) == "\127ELF" then return end
      -- Prefer native tools in an arm64 editor; Intel Go binaries found on
      -- this machine fail to spawn without translation (macOS error -86).
      if host.machine == "arm64" and prefix:sub(1, 8) == string.char(207, 250, 237, 254, 7, 0, 0, 1) then return end
    end
    local interpreter = prefix:match("^#!%s*(/%S+)")
    if interpreter and vim.fn.executable(interpreter) ~= 1 then return end
  end
  return path
end

function M.mason_root()
  return vim.fs.joinpath(vim.fn.stdpath("data"), "mason")
end

local function jdtls_root()
  return vim.fs.joinpath(vim.fn.stdpath("data"), "jdtls-1.64.0")
end

local jdtls_installing = false
local function install_jdtls()
  local root = jdtls_root()
  require("config.profile").assert_inside(root)
  if jdtls_installing or usable(vim.fs.joinpath(root, "bin", "jdtls")) then return end
  if usable(vim.fs.joinpath(M.mason_root(), "bin", "jdtls")) then return end
  local python = vim.fn.exepath("python3")
  if python == "" or vim.fn.executable("curl") ~= 1 then
    vim.notify("Eclipse JDTLS provisioning needs Python 3.12+ and curl.", vim.log.levels.WARN)
    return
  end

  local script = vim.fs.joinpath(vim.fn.stdpath("config"), "scripts", "install-jdtls.py")
  jdtls_installing = true
  vim.system({ python, script, root }, { text = true }, vim.schedule_wrap(function(result)
    jdtls_installing = false
    if result.code == 0 then
      vim.notify("JDTLS installed. Reopen the Java buffer to start it.")
    else
      vim.notify("JDTLS install failed: " .. vim.trim(result.stderr or ""), vim.log.levels.WARN)
    end
  end))
end

function M.resolve(command, directory)
  directory = directory or vim.fn.getcwd()
  local boundary = vim.fs.root(directory, { ".git", "ansible.cfg", "Chart.yaml", "package.json", "pyproject.toml" }) or directory
  local current = directory
  while current do
    for _, subdir in ipairs({ ".venv/bin", "node_modules/.bin", ".tools/bin" }) do
      local found = usable(vim.fs.joinpath(current, subdir, command))
      if found then return found, "project" end
    end
    if current == boundary then break end
    local parent = vim.fs.dirname(current)
    if parent == current then break end
    current = parent
  end
  local mason_bin = vim.fs.joinpath(M.mason_root(), "bin")
  for _, entry in ipairs(vim.split(vim.env.PATH or "", ":", { plain = true, trimempty = true })) do
    if vim.fs.normalize(entry) ~= mason_bin then
      local found = usable(vim.fs.joinpath(entry, command))
      if found then return found, "PATH" end
    end
  end
  local found = usable(vim.fs.joinpath(mason_bin, command))
  if found then return found, "Mason" end
  if command == "jdtls" then
    found = usable(vim.fs.joinpath(jdtls_root(), "bin", "jdtls"))
    if found then return found, "Eclipse milestone" end
  end
  if command == "ansible" or command == "ansible-doc" or command == "ansible-playbook" then
    found = usable(vim.fs.joinpath(M.mason_root(), "packages", "ansible-lint", "venv", "bin", command))
    if found then return found, "Mason ansible-lint environment" end
  end
end

function M.terraform(directory)
  local markers = vim.fs.find({ ".opentofu-version", ".tofu-version", ".terraform-version" }, { path = directory, upward = true })
  local preferred = markers[1] and (vim.fs.basename(markers[1]) == ".terraform-version" and "terraform" or "tofu")
  if preferred then return M.resolve(preferred, directory) end
  return M.resolve("terraform", directory) or M.resolve("tofu", directory)
end

function M.python(directory)
  local python3, source3 = M.resolve("python3", directory)
  local python, source = M.resolve("python", directory)
  if source3 == "project" then return python3, source3 end
  if source == "project" then return python, source end
  return python3 or python, source3 or source
end

function M.environment(directory)
  local paths = { vim.fs.joinpath(directory or vim.fn.getcwd(), "node_modules/.bin"), vim.fs.joinpath(directory or vim.fn.getcwd(), ".venv/bin") }
  for _, entry in ipairs(vim.split(vim.env.PATH or "", ":", { plain = true, trimempty = true })) do
    if not entry:find(vim.fn.expand("~/.local/share/nvim") .. "/", 1, true) then paths[#paths + 1] = entry end
  end
  paths[#paths + 1] = vim.fs.joinpath(M.mason_root(), "bin")
  paths[#paths + 1] = vim.fs.joinpath(M.mason_root(), "packages", "ansible-lint", "venv", "bin")
  -- Runtime Go commands must not download a newer SDK simply on file open.
  return { PATH = table.concat(paths, ":"), GOTOOLCHAIN = "local" }
end

function M.packages(groups)
  local packages, seen = {}, {}
  local definitions = require("languages").all()
  for _, group in ipairs(#groups > 0 and groups or require("languages").names) do
    assert(definitions[group], "Unknown language group: " .. group)
    for _, name in ipairs(definitions[group].packages) do
      if not seen[name] then packages[#packages + 1], seen[name] = name, true end
    end
  end
  return packages
end

function M.install(groups)
  local ok, packages = pcall(M.packages, groups)
  if not ok then vim.notify(packages, vim.log.levels.WARN); return end
  if vim.list_contains(packages, "jdtls") then
    -- The Mason registry points to an unavailable snapshot for this release.
    install_jdtls()
    packages = vim.tbl_filter(function(name) return name ~= "jdtls" end, packages)
  end
  -- Registry/download work happens only inside this explicit command.
  require("mason-registry").update(vim.schedule_wrap(function(success)
    if not success then vim.notify("Mason registry update failed. See :MasonLog.", vim.log.levels.WARN); return end
    local registry = require("mason-registry")
    for _, name in ipairs(packages) do
      local found, package = pcall(registry.get_package, name)
      if found and not package:is_installed() and not package:is_installing() then package:install()
      elseif not found then vim.notify("Mason package unavailable: " .. name, vim.log.levels.WARN) end
    end
    vim.cmd("Mason")
  end))
end

function M.show()
  local directory = vim.fs.dirname(vim.api.nvim_buf_get_name(0)) or vim.fn.getcwd()
  local lines = { "Tool precedence: project → PATH → isolated Mason → Eclipse JDTLS milestone" }
  for _, command in ipairs({ "terraform-ls", "terraform", "tofu", "tflint", "yaml-language-server", "helm_ls", "helm", "bash-language-server", "shellcheck", "shfmt", "ansible-language-server", "ansible", "ansible-lint", "prettier", "python3", "pyright-langserver", "ruff", "isort", "black", "go", "gopls", "goimports", "docker-langserver", "vscode-json-language-server", "lua-language-server", "stylua", "marksman", "markdownlint-cli2", "java", "jdtls", "google-java-format", "clangd", "clang-format" }) do
    local path, source = M.resolve(command, directory)
    lines[#lines + 1] = command .. ": " .. (path and (path .. " [" .. source .. "]") or "missing")
  end
  vim.notify(table.concat(lines, "\n"), vim.log.levels.INFO, { title = "Language tools" })
end

function M.setup()
  require("config.profile").assert_inside(jdtls_root())
  local root = M.mason_root()
  require("config.profile").assert_inside(root)
  for _, subdir in ipairs({ "bin", "packages", "share", "registries" }) do
    local path = vim.fs.joinpath(root, subdir)
    require("config.profile").assert_inside(path)
    if vim.fn.isdirectory(path) == 1 then
      for name in vim.fs.dir(path) do require("config.profile").assert_inside(vim.fs.joinpath(path, name)) end
    end
  end
  -- These variables affect this candidate and its children only. Keep package
  -- manager/runtime caches inside the checkout without changing HOME.
  local cache, data = vim.fn.stdpath("cache"), vim.fn.stdpath("data")
  local variables = {
    npm_config_cache = vim.fs.joinpath(cache, "npm"), PIP_CACHE_DIR = vim.fs.joinpath(cache, "pip"),
    UV_CACHE_DIR = vim.fs.joinpath(cache, "uv"), GOCACHE = vim.fs.joinpath(cache, "go-build"),
    GOMODCACHE = vim.fs.joinpath(cache, "go-mod"), GOPATH = vim.fs.joinpath(data, "go"),
    GOPLSCACHE = vim.fs.joinpath(cache, "gopls"), RUFF_CACHE_DIR = vim.fs.joinpath(cache, "ruff"),
    BLACK_CACHE_DIR = vim.fs.joinpath(cache, "black"), PYTHONPYCACHEPREFIX = vim.fs.joinpath(cache, "python-bytecode"),
    TEST_TELEMETRY_DIR = vim.fs.joinpath(cache, "go-telemetry"),
    ANSIBLE_HOME = vim.fs.joinpath(data, "ansible"), ANSIBLE_LOCAL_TEMP = vim.fs.joinpath(cache, "ansible", "tmp"),
    HELM_CACHE_HOME = vim.fs.joinpath(cache, "helm"), HELM_CONFIG_HOME = vim.fs.joinpath(data, "helm", "config"),
    HELM_DATA_HOME = vim.fs.joinpath(data, "helm", "data"), TFLINT_PLUGIN_DIR = vim.fs.joinpath(data, "tflint", "plugins"),
    TF_PLUGIN_CACHE_DIR = vim.fs.joinpath(cache, "terraform", "plugins"),
  }
  for key, path in pairs(variables) do
    require("config.profile").assert_inside(path)
    vim.fn.mkdir(path, "p")
    vim.env[key] = path
  end
  vim.env.CHECKPOINT_DISABLE = "1" -- Terraform's background update check/cache.
  require("mason").setup({ install_root_dir = root, PATH = "skip", registry_cache = { refresh = false },
    ui = { icons = plain and { package_installed = "+", package_pending = ">", package_uninstalled = "-" }
      or { package_installed = "✓", package_pending = "➜", package_uninstalled = "✗" } } })
  vim.api.nvim_create_user_command("LanguageToolsInstall", function(args) M.install(args.fargs) end,
    { nargs = "*", complete = function() return require("languages").names end, desc = "Explicitly install selected language tools through Mason" })
  vim.api.nvim_create_user_command("LanguageTools", M.show, { desc = "Show resolved and missing language tools" })
end

return M
