local function keys(input)
  vim.api.nvim_feedkeys(vim.keycode(input), "t", false)
  coroutine.yield()
end

local function split_widths()
  return vim.tbl_map(vim.api.nvim_win_get_width, vim.api.nvim_tabpage_list_wins(0))
end

local function exercise()
  vim.opt.clipboard = ""
  assert(vim.bo.filetype == "alpha", "Dashboard should open on startup without a file")
  assert(vim.fn.maparg(" wr", "n") ~= "", "Dashboard should expose the restore shortcut")

  local fixture = assert(vim.env.WORKFLOW_FIXTURE)
  vim.fn.mkdir(fixture, "p")
  vim.api.nvim_set_current_dir(fixture)
  vim.fn.writefile({ "session fixture" }, "session.txt")
  vim.cmd.edit("session.txt")
  vim.cmd.vsplit()

  local original = split_widths()
  keys(" sm")
  assert(not vim.deep_equal(split_widths(), original), "Space sm should maximize the active split")
  keys(" sm")
  assert(vim.deep_equal(split_widths(), original), "Second Space sm should restore the split widths")

  keys(" ws")
  local sessions = vim.fn.stdpath("data") .. "/sessions"
  assert(#vim.fn.globpath(sessions, "*.vim", false, true) == 1, "Space ws should save inside the isolated profile")
  vim.cmd.only()
  keys(" wr")
  assert(#vim.api.nvim_tabpage_list_wins(0) == 2, "Space wr should reopen the saved splits")
  assert(vim.fn.expand("%:t") == "session.txt", "Space wr should reopen the saved file")

  vim.cmd.only()
  vim.cmd.edit("index.html")
  assert(vim.bo.filetype == "html" and vim.treesitter.get_parser(0), "HTML fixture needs its parser")
  keys("i<div><Esc>")
  assert(vim.api.nvim_get_current_line() == "<div></div>", "Typing an opening tag should insert its closing tag")
  keys("0lciwspan<Esc>")
  assert(vim.api.nvim_get_current_line() == "<span></span>", "Renaming the opening tag should rename its pair")
end

local test = coroutine.create(exercise)
local function step()
  local ok, err = coroutine.resume(test)
  if ok and coroutine.status(test) ~= "dead" then
    vim.defer_fn(step, 150)
    return
  end
  if not ok then print(debug.traceback(test, err)) end
  vim.cmd(ok and "qa!" or "cquit")
end

-- Register before init without passing a post-startup command that Alpha skips.
vim.api.nvim_create_autocmd("VimEnter", { once = true, callback = function() vim.schedule(step) end })
