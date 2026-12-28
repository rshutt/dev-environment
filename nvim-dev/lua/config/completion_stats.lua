local M = {}
local sources = { "nvim_lsp", "luasnip", "buffer", "path", "other" }
local allowed = {}
for _, source in ipairs(sources) do allowed[source] = true end
local unsubscribe
local warned = false

local function path()
  local directory = vim.fs.joinpath(vim.fn.stdpath("state"), "completion-metrics")
  local file = vim.fs.joinpath(directory, "accepted-sources.log")
  -- Do not follow an accidentally linked metrics directory/file outside the
  -- isolated profile. Opening/reading metrics must never affect editing.
  for _, target in ipairs({ directory, file }) do
    local stat = vim.uv.fs_lstat(target)
    assert(not stat or stat.type == (target == directory and "directory" or "file"), "Metrics path is not a regular file/directory")
  end
  return directory, file
end

local function safely(action)
  local ok, result = pcall(action)
  if not ok and not warned then
    warned = true
    vim.schedule(function() vim.notify("Completion metrics unavailable: " .. tostring(result), vim.log.levels.WARN) end)
  end
  return ok, result
end

function M.record(source)
  -- A short append keeps independent Neovim sessions from overwriting one
  -- another's totals. Only this fixed set of source names can reach disk.
  source = allowed[source] and source or "other"
  return safely(function()
    local directory, file = path()
    vim.fn.mkdir(directory, "p", "0700")
    local fd = assert(vim.uv.fs_open(file, "a", 384))
    local written, err = vim.uv.fs_write(fd, source .. "\n", -1)
    vim.uv.fs_close(fd)
    assert(written == #source + 1, err or "Incomplete metrics write")
  end)
end

function M.read()
  local counts = {}
  for _, source in ipairs(sources) do counts[source] = 0 end
  local ok = safely(function()
    local _, file = path()
    if vim.fn.filereadable(file) == 1 then
      for _, source in ipairs(vim.fn.readfile(file)) do
        if allowed[source] then counts[source] = counts[source] + 1 end
      end
    end
  end)
  return counts, ok
end

function M.reset()
  local ok = safely(function()
    local directory, file = path()
    vim.fn.mkdir(directory, "p", "0700")
    local fd = assert(vim.uv.fs_open(file, "w", 384))
    vim.uv.fs_close(fd)
  end)
  if ok then vim.notify("Completion selection counts reset.") end
end

function M.show()
  local counts, ok = M.read()
  if not ok then return end
  local total = 0
  for _, count in pairs(counts) do total = total + count end
  local lines = { "Accepted completions: " .. total }
  for _, source in ipairs(sources) do
    lines[#lines + 1] = string.format("%-10s %6d  %5.1f%%", source, counts[source], total > 0 and 100 * counts[source] / total or 0)
  end
  vim.notify(table.concat(lines, "\n"), vim.log.levels.INFO, { title = "Completion sources" })
end

function M.setup(cmp)
  if unsubscribe then unsubscribe() end
  unsubscribe = cmp.event:on("confirm_done", function(event)
    M.record(event.entry.source.name)
  end)
  vim.api.nvim_create_user_command("CompletionStats", M.show, { desc = "Show local accepted-completion source counts" })
  vim.api.nvim_create_user_command("CompletionStatsReset", M.reset, { desc = "Reset local completion counts across sessions" })
end

return M
