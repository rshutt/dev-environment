local function no_private(text)
  for _, codepoint in ipairs(vim.fn.str2list(text, true)) do
    assert(not ((codepoint >= 0xE000 and codepoint <= 0xF8FF)
      or (codepoint >= 0xF0000 and codepoint <= 0xFFFFD)
      or (codepoint >= 0x100000 and codepoint <= 0x10FFFD)), "Private-use glyph in UI: " .. text)
  end
end

local function pause()
  coroutine.yield()
end

local function exercise()
  local plain = vim.env.DEV_ENV_PLAIN_FONTS == "1"
  assert(require("config.appearance").plain_fonts == plain)
  assert(require("lualine").get_config().options.icons_enabled == not plain)
  local expected = plain and "E" or " "
  assert(vim.diagnostic.config().signs.text[vim.diagnostic.severity.ERROR] == expected)
  local completion = require("cmp").get_config().formatting.format({}, { kind = "Function", abbr = "example" })
  if not plain then
    print("Default Nerd Font appearance passed")
    return
  end
  assert(completion.kind == "Function")
  local fixture = vim.fs.joinpath(vim.fn.stdpath("config"), ".profile", "appearance-fixture")
  vim.fn.mkdir(fixture, "p")
  vim.fn.writefile({ "example" }, fixture .. "/sample.txt")
  vim.api.nvim_set_current_dir(fixture)
  vim.cmd.edit("sample.txt")
  vim.diagnostic.set(vim.api.nvim_create_namespace("AppearanceFixture"), 0, {
    { lnum = 0, col = 0, severity = vim.diagnostic.severity.ERROR, message = "fixture error" },
  })
  pause()
  require("lualine").refresh()
  local status = vim.api.nvim_eval_statusline(vim.o.statusline, { maxwidth = 160 }).str
  assert(#status > 0, "Statusline should render")
  no_private(status)
  vim.cmd.tabnew()
  local tabs = vim.api.nvim_eval_statusline(vim.o.tabline, { use_tabline = true, maxwidth = 160 }).str
  no_private(tabs)
  vim.cmd.tabclose()

  require("nvim-tree.api").tree.open({ path = fixture })
  pause()
  no_private(table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), "\n"))
  require("nvim-tree.api").tree.close()

  require("trouble").open({ mode = "diagnostics", focus = true })
  pause()
  local found = false
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.bo[buf].filetype == "trouble" then
      local text = table.concat(vim.api.nvim_buf_get_lines(buf, 0, -1, false), "\n")
      no_private(text)
      found = found or text:find("fixture error", 1, true) ~= nil
    end
  end
  assert(found, "Trouble should display the diagnostic")
  require("trouble").close()
  require("telescope.builtin").find_files({ cwd = fixture })
  pause()
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.bo[buf].filetype == "TelescopeResults" then
      no_private(table.concat(vim.api.nvim_buf_get_lines(buf, 0, -1, false), "\n"))
    end
  end
  require("telescope.actions").close(vim.api.nvim_get_current_buf())
  assert(not vim.fn.execute("messages"):find("Invalid sign text", 1, true))
  print("Plain completion, diagnostics, statusline, tabs, tree, Trouble and picker rendering passed")
end

local thread = coroutine.create(exercise)
local function step()
  local ok, err = coroutine.resume(thread)
  if ok and coroutine.status(thread) ~= "dead" then
    vim.defer_fn(step, 200)
    return
  end
  if not ok then print(debug.traceback(thread, err)) end
  vim.cmd(ok and "qa!" or "cquit")
end
vim.defer_fn(step, 200)
