local M = {}

-- Resolve existing ancestors too: a not-yet-created directory may sit below
-- a symlink. A lexical prefix alone would not protect the daily profile.
local function resolve(path, seen)
  path = vim.fs.normalize(vim.fn.fnamemodify(path, ":p"))
  seen = seen or {}
  local suffix = {}
  local resolved
  while true do
    resolved = vim.uv.fs_realpath(path)
    if resolved then break end
    -- realpath fails for dangling links too. Follow the link explicitly so
    -- a not-yet-created external target cannot bypass the containment check.
    local target = vim.uv.fs_readlink(path)
    if target then
      assert(not seen[path], "Cyclic profile symlink: " .. path)
      seen[path] = true
      if target:sub(1, 1) ~= "/" then target = vim.fs.joinpath(vim.fs.dirname(path), target) end
      resolved = resolve(target, seen)
      break
    end
    table.insert(suffix, 1, vim.fs.basename(path))
    local parent = vim.fs.dirname(path)
    assert(parent and parent ~= path, "Cannot resolve profile path: " .. path)
    path = parent
  end
  for _, part in ipairs(suffix) do
    resolved = vim.fs.joinpath(resolved, part)
  end
  return resolved
end

function M.assert_inside(path)
  local root = resolve(vim.fn.stdpath("config"))
  assert(resolve(path):sub(1, #root + 1) == root .. "/", "Profile path leaves this checkout: " .. path)
end

function M.check(root)
  root = resolve(root)
  local launch = "Launch this checkout with ./scripts/nvim-dev"
  assert(vim.env.NVIM_APPNAME == "nvim-dev", launch)
  assert(resolve(vim.fn.stdpath("config")) == root, launch .. " (configuration path mismatch)")

  for _, kind in ipairs({ "data", "state", "cache" }) do
    local path = resolve(vim.fn.stdpath(kind))
    assert(path:sub(1, #root + 1) == root .. "/", launch .. " (" .. kind .. " must stay inside the checkout)")
  end
  -- Existing manager/plugin directories must not redirect installation or
  -- updates into a different profile via a symlink.
  local manager_root = vim.fs.joinpath(vim.fn.stdpath("data"), "lazy")
  local managed = { manager_root }
  if vim.fn.isdirectory(manager_root) == 1 then
    for name in vim.fs.dir(manager_root) do
      managed[#managed + 1] = vim.fs.joinpath(manager_root, name)
    end
  end
  for _, directory in ipairs(managed) do
    assert(resolve(directory):sub(1, #root + 1) == root .. "/", launch .. " (plugin directory escapes the checkout)")
  end
  if vim.env.NVIM_LOG_FILE and vim.env.NVIM_LOG_FILE ~= "" then
    local log = resolve(vim.env.NVIM_LOG_FILE)
    assert(log:sub(1, #root + 1) == root .. "/", launch .. " (log file must stay inside the checkout)")
  end
end

return M
