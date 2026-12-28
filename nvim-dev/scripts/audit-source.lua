-- Inspect declarations with inert plugin proxies; never start the live profile.
-- Run through scripts/audit-source.py so writable paths stay in this repository.
local root = assert(vim.env.AUDIT_LIVE_CONFIG)
local output = assert(vim.env.AUDIT_SOURCE_OUTPUT)
local result = { specs = {}, maps = {}, setups = {}, defaults = {}, autocmds = {}, errors = {}, syntax = {} }
local source, context = "", "global"
local proxies = setmetatable({}, { __mode = "k" })
local function clean(value, seen)
  if type(value) == "function" then return "<function>" end
  if type(value) ~= "table" then return value end
  if proxies[value] then return "<" .. proxies[value] .. ">" end
  seen = seen or {}
  if seen[value] then return "<cycle>" end
  seen[value] = true
  local out = {}
  for k, v in pairs(value) do out[k] = clean(v, seen) end
  seen[value] = nil
  return out
end
local function proxy(name)
  local p = {}
  proxies[p] = name
  return setmetatable(p, {
    __index = function(_, key) return proxy(name .. "." .. tostring(key)) end,
    __call = function(_, ...)
      if name:match("%.setup$") or name == "cmp.mapping.preset.insert" then
        table.insert(result.setups, { source = source, module = name, args = clean({ ... }) })
      end
      return proxy(name .. "()")
    end,
    __add = function() return proxy(name .. "+action") end,
  })
end
local real_require = require
local real_create_autocmd = vim.api.nvim_create_autocmd
local callbacks = {}
vim.api.nvim_create_autocmd = function(events, opts)
  table.insert(result.autocmds, { source = source, events = events, opts = clean(opts) })
  if events == "LspAttach" then callbacks[#callbacks + 1] = { source, opts.callback } end
  return 1
end
vim.keymap.set = function(mode, lhs, rhs, opts)
  local info = debug.getinfo(2, "l")
  table.insert(result.maps, {
    source = source, line = info.currentline, context = context,
    mode = clean(mode), lhs = lhs,
    rhs = type(rhs) == "string" and rhs or proxies[rhs] or "<function>", opts = clean(opts or {}),
  })
end
vim.cmd = proxy("vim.cmd")
_G.require = function(name)
  if name == "telescope.config" then return { values = {} } end
  return proxy(name)
end
local function inspect_spec(spec, parent)
  if type(spec) == "string" then spec = { spec } end
  if type(spec) ~= "table" then return end
  if type(spec[1]) ~= "string" then
    for _, child in ipairs(spec) do inspect_spec(child, parent) end
    return
  end
  table.insert(result.specs, { source = source, parent = parent, spec = clean(spec) })
  if type(spec.dependencies) == "string" then inspect_spec(spec.dependencies, spec[1]) end
  if type(spec.dependencies) == "table" then
    for _, dep in ipairs(spec.dependencies) do inspect_spec(dep, spec[1]) end
  end
  for _, key in ipairs(spec.keys or {}) do
    table.insert(result.maps, { source = source, context = "lazy key trigger", mode = key.mode or "n",
      lhs = key[1], rhs = clean(key[2]), opts = { desc = key.desc } })
  end
  if type(spec.config) == "function" then
    local ok, err = pcall(spec.config)
    if not ok then table.insert(result.errors, { source = source, error = tostring(err) }) end
  end
  if spec.opts and type(spec.opts.on_attach) == "function" then
    context = "Git-attached buffer"
    package.loaded.gitsigns = proxy("gitsigns")
    local ok, err = pcall(spec.opts.on_attach, 1)
    if not ok then table.insert(result.errors, { source = source, error = tostring(err) }) end
    context = "global"
  end
end
for _, path in ipairs(vim.fn.glob(root .. "/**/*.lua", false, true)) do
  local chunk, err = loadfile(path)
  result.syntax[path:sub(#root + 2)] = err or "ok"
end
for _, rel in ipairs({ "lua/randall/core/keymaps.lua", "lua/randall/lsp.lua" }) do
  source = rel
  local ok, err = pcall(dofile, root .. "/" .. rel)
  if not ok then table.insert(result.errors, { source = source, error = tostring(err) }) end
end
for _, path in ipairs(vim.fn.glob(root .. "/lua/randall/plugins/**/*.lua", false, true)) do
  source = path:sub(#root + 2)
  local ok, spec = pcall(dofile, path)
  if ok then
    if type(spec[2]) == "string" then
      for _, item in ipairs(spec) do inspect_spec(item) end
    else
      inspect_spec(spec)
    end
  else
    table.insert(result.errors, { source = source, error = tostring(spec) })
  end
end
for _, cb in ipairs(callbacks) do
  source, context = cb[1], "LSP-attached buffer"
  local ok, err = pcall(cb[2], { buf = 1 })
  if not ok then table.insert(result.errors, { source = source, error = tostring(err) }) end
end
local plugins = assert(vim.env.AUDIT_PLUGIN_ROOT)
local function defaults(plugin, rel, inspect)
  source, context = plugin .. "/" .. rel, "plugin default (local context)"
  local ok, value = pcall(dofile, plugins .. "/" .. source)
  if ok then
    local good, data = pcall(inspect, value)
    if good then result.defaults[plugin] = clean(data)
    else table.insert(result.errors, { source = source, error = tostring(data) }) end
  else table.insert(result.errors, { source = source, error = tostring(value) }) end
end
defaults("nvim-tree.lua", "lua/nvim-tree/keymap.lua", function(m) m.on_attach_default(1); return {} end)
defaults("nvim-surround", "plugin/nvim-surround.lua", function() return {} end)
defaults("Comment.nvim", "lua/Comment/config.lua", function(m) return m.config end)
defaults("telescope.nvim", "lua/telescope/mappings.lua", function(m) return m.default_mappings end)
defaults("dressing.nvim", "lua/dressing/config.lua", function(m) return m end)
defaults("trouble.nvim", "lua/trouble/config/init.lua", function(m)
  for i = 1, 30 do
    local key, value = debug.getupvalue(m.get, i)
    if key == "defaults" then return value end
  end
  error("could not inspect defaults upvalue")
end)
_G.require = real_require
vim.api.nvim_create_autocmd = real_create_autocmd
vim.fn.writefile({ vim.json.encode(result) }, output)
