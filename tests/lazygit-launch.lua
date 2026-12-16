-- A recording executable validates the launcher without installing LazyGit.
local report = {}
local ok, err = xpcall(function()
  vim.o.lines, vim.o.columns = 40, 140
  vim.api.nvim_set_current_dir(assert(vim.env.NAVIGATION_FIXTURE))
  local previous = vim.env.CONFIG_DIR
  local mapping = vim.fn.maparg(" lg", "n", false, true)
  mapping.callback()
  assert(vim.wait(3000, function()
    return vim.fn.filereadable(vim.env.FAKE_LAZYGIT_TRACE) == 1 and #vim.fn.readfile(vim.env.FAKE_LAZYGIT_TRACE) >= 3
  end), "LazyGit recording job did not finish writing its arguments")
  local lines = vim.fn.readfile(vim.env.FAKE_LAZYGIT_TRACE)
  local path = vim.g.lazygit_config_file_path
  assert(lines[1] == vim.fs.dirname(path), "child config/state directory escaped profile")
  assert(lines[2] == "-ucf" and lines[3] == path, "custom config was not passed literally")
  assert(vim.fn.filereadable(path) == 1, "isolated config was not created")
  assert(vim.env.CONFIG_DIR == previous, "parent environment was not restored")
  report.config_and_state_isolated = true
  report.parent_environment_restored = true
end, debug.traceback)
report.ok = ok
if not ok then report.error = err end
vim.fn.writefile({ vim.json.encode(report) }, assert(vim.env.NAVIGATION_REPORT))
