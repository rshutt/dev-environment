-- Real picker, explorer and Git actions. Every file/index is a disposable fixture.
local report = { checks = {} }
local function check(name, condition)
  assert(condition, name)
  report.checks[#report.checks + 1] = name
end
local function wait_for(name, predicate)
  local ok = vim.wait(5000, predicate, 10)
  if not ok then
    report.failure_context = { mode = vim.api.nvim_get_mode().mode, buffer = vim.api.nvim_buf_get_name(0), error = vim.v.errmsg,
      messages = vim.fn.execute("messages"), buffers = {} }
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      if vim.api.nvim_buf_is_loaded(buf) then report.failure_context.buffers[#report.failure_context.buffers + 1] = vim.api.nvim_buf_get_name(buf) end
    end
  end
  check(name, ok)
end
local function keys(input)
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(input, true, false, true), "xt", false)
end
local function invoke(lhs, mode)
  local mapping = vim.fn.maparg(lhs, mode or "n", false, true)
  assert(next(mapping), "missing mapping: " .. lhs)
  if mapping.callback then mapping.callback() else keys(lhs) end
end
local function edit(path)
  vim.api.nvim_cmd({ cmd = "edit", args = { path }, magic = { file = false } }, {})
end
local function git(path, ...)
  local args = { "git", "-C", path }
  vim.list_extend(args, { ... })
  local result = vim.system(args, { text = true }):wait()
  assert(result.code == 0, result.stderr)
  return result.stdout
end
local function close_floats()
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if vim.api.nvim_win_get_config(win).relative ~= "" then vim.api.nvim_win_close(win, true) end
  end
end
local function close_diffs()
  vim.cmd("diffoff!")
  vim.cmd("only")
end

local function exercise()
  local fixture = assert(vim.env.NAVIGATION_FIXTURE)
  local tracked = vim.fs.joinpath(fixture, "tracked file.txt")
  vim.api.nvim_set_current_dir(fixture)
  edit(tracked)
  vim.opt.clipboard = "" -- Do not change the user's system clipboard during tests.
  vim.o.lines, vim.o.columns = 40, 140
  for _, lhs in ipairs({ " ee", " ef", " ec", " er", " ff", " fr", " fs", " fc", " fh", " ft", " fb", " fn", " D", "[t", "]t", " gd", "gdh", "gdl", " gr", " gw", " gs", " lg" }) do
    check("preserved mapping " .. lhs, vim.fn.maparg(lhs, "n") ~= "")
  end

  if vim.env.NAVIGATION_TEST_PHASE ~= "git" then
  local tree = require("nvim-tree.api")
  invoke(" ee")
  wait_for("explorer opens", tree.tree.is_visible)
  check("familiar explorer width", vim.api.nvim_win_get_width(0) == 35)
  invoke(" ec"); invoke(" er"); invoke(" ee")
  check("explorer toggles closed", not tree.tree.is_visible())
  invoke(" ef")
  wait_for("explorer selects current file", function()
    local node = tree.tree.get_node_under_cursor()
    return node and node.absolute_path == tracked
  end)
  tree.node.open.edit()
  check("tree opens literal filename", vim.api.nvim_buf_get_name(0) == tracked)
  tree.tree.close()

  local state = require("telescope.actions.state")
  local actions = require("telescope.actions")
  local function picker(lhs, count)
    invoke(lhs)
    wait_for("picker opens " .. lhs, function() return vim.bo.filetype == "TelescopePrompt" end)
    local prompt = vim.api.nvim_get_current_buf()
    local selected = state.get_current_picker(prompt)
    wait_for("picker results " .. lhs, function()
      return selected.manager and selected.manager:num_results() >= (count or 1)
    end)
    return prompt, selected
  end
  local function select_entry(selected, text)
    local index = 0
    for entry in selected.manager:iter() do
      index = index + 1
      if tostring(entry.value):find(text, 1, true) then
        selected:set_selection(selected:get_row(index))
        return entry
      end
    end
    error("entry not found: " .. text)
  end
  local prompt, selected = picker(" ff", 4)
  for entry in selected.manager:iter() do
    check("file picker respects gitignore: " .. tostring(entry.value), not tostring(entry.value):find("ignored.txt", 1, true))
  end
  select_entry(selected, "search.txt")
  actions.select_default(prompt)
  wait_for("file picker opens selected file", function() return vim.api.nvim_buf_get_name(0) == vim.fs.joinpath(fixture, "search.txt") end)

  prompt, selected = picker(" fb")
  actions.close(prompt)
  vim.v.oldfiles = { tracked }
  prompt, selected = picker(" fr")
  actions.close(prompt)
  prompt, selected = picker(" fh")
  actions.close(prompt)
  -- Keep glyph insertion isolated from the tracked Git fixture.
  vim.api.nvim_set_current_buf(vim.api.nvim_create_buf(false, true))
  prompt, selected = picker(" fn", 1)
  local entry = state.get_selected_entry()
  local glyph = entry.value.char
  actions.select_default(prompt)
  check("glyph picker inserts glyph", vim.api.nvim_get_current_line():find(glyph, 1, true) ~= nil)

  edit(tracked)
  local ns = vim.api.nvim_create_namespace("navigation-fixture")
  vim.diagnostic.set(ns, 0, { { lnum = 0, col = 0, message = "fixture diagnostic", severity = vim.diagnostic.severity.WARN } })
  prompt, selected = picker(" D")
  actions.close(prompt)
  vim.diagnostic.reset(ns)
  vim.api.nvim_exec_autocmds("LspAttach", { buffer = vim.api.nvim_get_current_buf() })
  for _, lhs in ipairs({ "gR", "gi", "gt" }) do
    check("buffer LSP picker key " .. lhs, vim.fn.maparg(lhs, "n", false, true).buffer == 1)
  end

  if vim.fn.executable("rg") == 1 then
    edit(vim.fs.joinpath(fixture, "search.txt"))
    vim.api.nvim_win_set_cursor(0, { 2, 0 })
    prompt, selected = picker(" fc")
    check("word search result", selected.manager:get_entry(1).text:find("needle_navigation", 1, true) ~= nil)
    actions.close(prompt)
    prompt, selected = picker(" fs", 0)
    selected:set_prompt("needle_navigation")
    wait_for("live grep finds text", function() return selected.manager:num_results() >= 1 end)
    check("live grep points to fixture", selected.manager:get_entry(1).text:find("needle_navigation", 1, true) ~= nil)
    actions.close(prompt)
    wait_for("TODO setup ready", function() return require("todo-comments.config").loaded end)
    prompt, selected = picker(" ft")
    check("TODO project search", selected.manager:get_entry(1).text:find("navigation fixture", 1, true) ~= nil)
    actions.close(prompt)
  else
    local notices = {}
    local notify = vim.notify
    vim.notify = function(message) notices[#notices + 1] = message end
    invoke(" fs"); invoke(" fc"); invoke(" ft")
    vim.notify = notify
    check("missing ripgrep is explained", #notices == 3 and notices[1]:find("ripgrep", 1, true) ~= nil)
    check("missing ripgrep does not open a broken picker", vim.bo.filetype ~= "TelescopePrompt")
  end

  prompt, selected = picker(" ff", 4)
  check("picker Ctrl-j/Ctrl-k/Ctrl-q retained", vim.fn.maparg("<C-j>", "i") ~= "" and vim.fn.maparg("<C-k>", "i") ~= "" and vim.fn.maparg("<C-q>", "i") ~= "")
  select_entry(selected, "search.txt")
  actions.toggle_selection(prompt)
  invoke("<C-q>", "i")
  wait_for("selected results populate quickfix", function() return #vim.fn.getqflist() == 1 end)
  check("quickfix contains selected path", vim.api.nvim_buf_get_name(vim.fn.getqflist()[1].bufnr) == vim.fs.joinpath(fixture, "search.txt"))
  vim.cmd("cclose")
  report.native_sorter = require("config.pickers").native_sorter
  report.ripgrep_available = vim.fn.executable("rg") == 1
  return
  end

  edit(tracked)
  local gs = require("gitsigns")
  wait_for("Git buffer attached with one hunk", function()
    local hunks = gs.get_hunks()
    return vim.b.gitsigns_head ~= nil and hunks and #hunks == 1
  end)
  for _, lhs in ipairs({ "]h", "[h", " hs", " hr", " hS", " hR", " hu", " hp", " hb", " hB", " hd", " hD" }) do
    check("buffer Git key " .. lhs, vim.fn.maparg(lhs, "n", false, true).buffer == 1)
  end
  vim.api.nvim_win_set_cursor(0, { 1, 0 })
  invoke("]h")
  wait_for("next hunk navigation", function() return vim.fn.line(".") == 2 end)
  report.hunk_mode_before = vim.api.nvim_get_mode().mode
  keys("yih")
  report.hunk_mode_after = vim.api.nvim_get_mode().mode
  wait_for("hunk text object", function() return vim.fn.getreg('"'):find("new text", 1, true) ~= nil end)
  invoke(" hp")
  wait_for("hunk preview opens", function()
    for _, win in ipairs(vim.api.nvim_list_wins()) do if vim.api.nvim_win_get_config(win).relative ~= "" then return true end end
    return false
  end)
  close_floats()
  invoke(" hs")
  wait_for("stage hunk changes index", function() return git(fixture, "diff", "--cached"):find("+new text", 1, true) ~= nil end)
  invoke(" hu")
  wait_for("undo last stage clears index", function() return git(fixture, "diff", "--cached") == "" and #(gs.get_hunks() or {}) == 1 end)

  vim.api.nvim_win_set_cursor(0, { 2, 0 }); keys("V")
  invoke(" hs", "x"); keys("<Esc>")
  wait_for("visual stage changes index", function() return git(fixture, "diff", "--cached"):find("+new text", 1, true) ~= nil end)
  invoke(" hu")
  wait_for("visual stage can be undone", function() return git(fixture, "diff", "--cached") == "" and #(gs.get_hunks() or {}) == 1 end)
  keys("V"); invoke(" hr", "x"); keys("<Esc>")
  wait_for("visual reset restores buffer", function() return vim.api.nvim_buf_get_lines(0, 1, 2, false)[1] == "old text" end)
  vim.cmd.write()

  vim.api.nvim_buf_set_lines(0, 1, 2, false, { "stage buffer text" }); vim.cmd.write()
  wait_for("new hunk reflects buffer edit", function()
    local hunks = gs.get_hunks() or {}
    return #hunks == 1 and table.concat(hunks[1].lines, "\n"):find("+stage buffer text", 1, true) ~= nil
  end)
  invoke(" hS")
  wait_for("stage buffer changes index", function() return git(fixture, "diff", "--cached"):find("+stage buffer text", 1, true) ~= nil end)
  git(fixture, "restore", "--staged", "--", "tracked file.txt")
  gs.refresh()
  wait_for("index refresh completed", function() return #(gs.get_hunks() or {}) == 1 end)
  invoke(" hR")
  wait_for("reset buffer restores index contents", function() return vim.api.nvim_buf_get_lines(0, 1, 2, false)[1] == "old text" end)
  vim.cmd.write()
  local blame = require("gitsigns.config").config.current_line_blame
  invoke(" hB"); check("blame toggle", require("gitsigns.config").config.current_line_blame ~= blame); invoke(" hB")
  invoke(" hb"); vim.wait(150); close_floats()
  invoke(" hD"); wait_for("diff against parent opens", function() return #vim.api.nvim_list_wins() >= 2 end); close_diffs()
  edit(tracked)

  vim.api.nvim_buf_set_lines(0, 1, 2, false, { "Fugitive staged text" })
  invoke(" gw")
  wait_for("Fugitive write saves and stages", function() return git(fixture, "diff", "--cached"):find("+Fugitive staged text", 1, true) ~= nil end)
  invoke(" gs")
  wait_for("Fugitive status buffer opens", function() return vim.bo.filetype == "fugitive" end)
  check("status lists staged file", table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), "\n"):find("tracked file.txt", 1, true) ~= nil)
  vim.cmd.close()
  edit(tracked)
  invoke(" gd"); wait_for("Fugitive vertical diff opens", function() return #vim.api.nvim_list_wins() >= 2 and vim.wo.diff end); close_diffs()

  local merge = assert(vim.env.NAVIGATION_MERGE_FIXTURE)
  local conflict = vim.fs.joinpath(merge, "conflict.txt")
  vim.api.nvim_set_current_dir(merge); edit(conflict)
  invoke(" gd")
  wait_for("three-way merge opens", function() return #vim.api.nvim_list_wins() == 3 end)
  local function result_window()
    for _, win in ipairs(vim.api.nvim_list_wins()) do
      if vim.api.nvim_buf_get_name(vim.api.nvim_win_get_buf(win)) == conflict then vim.api.nvim_set_current_win(win); return end
    end
    error("merge result window missing")
  end
  result_window(); keys("gg")
  -- diffget accepts the current diff chunk, not necessarily the whole conflict.
  for _ = 1, 5 do
    invoke("gdh")
    if table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), "\n") == "ours" then break end
  end
  check("gdh accepts index side 2", table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), "\n") == "ours")
  vim.cmd("edit!"); vim.cmd("diffupdate"); keys("gg")
  for _ = 1, 5 do
    invoke("gdl")
    if table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), "\n") == "theirs" then break end
  end
  local merged = table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), "\n")
  check("gdl retrieves index side 3 chunks", merged:find("theirs", 1, true) ~= nil and not merged:find("<<<<<<<", 1, true) and not merged:find(">>>>>>>", 1, true))
  vim.cmd.write(); close_diffs()

  local rebase = assert(vim.env.NAVIGATION_REBASE_FIXTURE)
  vim.api.nvim_set_current_dir(rebase); edit(vim.fs.joinpath(rebase, "conflict.txt"))
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { "resolved" }); vim.cmd.write()
  git(rebase, "add", "conflict.txt")
  report.rebase_context = { gitdir = vim.fn.FugitiveGitDir(), cwd = vim.fn.getcwd(), mode = vim.api.nvim_get_mode().mode }
  check("rebase key retains Fugitive continuation", vim.fn.maparg(" gr", "n") == "<Cmd>Git rebase --continue<CR>" or vim.fn.maparg(" gr", "n") == "<cmd>Git rebase --continue<CR>")
  -- Headless jobs have no interactive commit-message editor. Exercise the same
  -- Fugitive operation with a fixture-only editor override; the user's mapping
  -- continues to use the normal interactive editor.
  vim.cmd("Git -c core.editor=true rebase --continue")
  wait_for("rebase continue completes", function()
    return not vim.uv.fs_stat(vim.fs.joinpath(rebase, ".git", "rebase-merge"))
      and not vim.uv.fs_stat(vim.fs.joinpath(rebase, ".git", "rebase-apply"))
  end)
  check("rebased commit contains resolution", git(rebase, "show", "HEAD:conflict.txt") == "resolved\n")
  if vim.fn.executable("lazygit") ~= 1 then
    local notify, message = vim.notify, nil
    vim.notify = function(text) message = text end
    invoke(" lg")
    vim.notify = notify
    check("missing LazyGit is explained", message and message:find("optional", 1, true) ~= nil)
  end
  check("LazyGit config stays in profile", vim.g.lazygit_config_file_path:sub(1, #vim.fn.stdpath("state")) == vim.fn.stdpath("state"))
  for _, lhs in ipairs({ "<C-h>", "<C-j>", "<C-k>", "<C-l>", "<C-\\>" }) do check("split navigator key " .. lhs, vim.fn.maparg(lhs, "n") ~= "") end
  report.native_sorter = require("config.pickers").native_sorter
  report.ripgrep_available = vim.fn.executable("rg") == 1
end

local ok, err = xpcall(exercise, debug.traceback)
report.ok = ok
if not ok then report.error = err end
vim.fn.writefile({ vim.json.encode(report) }, assert(vim.env.NAVIGATION_REPORT))
