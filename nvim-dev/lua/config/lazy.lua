local plain = require("config.appearance").plain_fonts

local M = {}

local function fail(message)
  vim.notify(message .. "\nCore editing is available. Retry after resolving the problem.", vim.log.levels.ERROR, { title = "Plugin setup" })
  return false
end

local function run(args)
  local ok, process = pcall(vim.system, args, { text = true })
  if not ok then
    return false, tostring(process)
  end
  local result = process:wait(30000)
  return result.code == 0, result.stderr or result.stdout or ""
end

function M.setup()
  local path = vim.fs.joinpath(vim.fn.stdpath("data"), "lazy", "lazy.nvim")
  local lockfile = vim.fs.joinpath(vim.fn.stdpath("config"), "lazy-lock.json")
  if not vim.uv.fs_stat(path) then
    if vim.fn.executable("git") ~= 1 then
      return fail("Git is required to install lazy.nvim.")
    end
    local ok, lock = pcall(function()
      return vim.json.decode(table.concat(vim.fn.readfile(lockfile), "\n"))
    end)
    local revision = ok and type(lock) == "table" and type(lock["lazy.nvim"]) == "table" and lock["lazy.nvim"].commit
    if type(revision) ~= "string" or #revision ~= 40 or not revision:match("^%x+$") then
      return fail("A valid lazy.nvim revision is required in lazy-lock.json.")
    end

    vim.fn.mkdir(vim.fs.dirname(path), "p")
    local temporary = path .. ".bootstrap-" .. vim.uv.os_getpid()
    if vim.uv.fs_stat(temporary) then
      return fail("An incomplete bootstrap already exists: " .. temporary)
    end
    local cloned, output = run({ "git", "clone", "--filter=blob:none", "--no-checkout", "https://github.com/folke/lazy.nvim.git", temporary })
    if cloned then
      cloned, output = run({ "git", "-C", temporary, "checkout", "--detach", revision })
    end
    if not cloned then
      vim.fn.delete(temporary, "rf") -- Only the temporary checkout created above.
      return fail("Could not bootstrap lazy.nvim:\n" .. output)
    end
    local renamed, err = vim.uv.fs_rename(temporary, path)
    if not renamed then
      vim.fn.delete(temporary, "rf")
      return fail("Could not finish lazy.nvim bootstrap: " .. tostring(err))
    end
  end

  if vim.fn.filereadable(vim.fs.joinpath(path, "lua", "lazy", "init.lua")) ~= 1 then
    return fail("The lazy.nvim checkout is incomplete: " .. path)
  end
  vim.opt.runtimepath:prepend(path)
  local ok, err = pcall(function()
    require("lazy").setup({
      spec = require("plugins"),
      lockfile = lockfile,
      defaults = { lazy = false },
      local_spec = false,
      ui = plain and {
        icons = {
          cmd = "cmd ", config = "cfg ", debug = "dbg ", event = "evt ", favorite = "* ",
          ft = "ft ", init = "init ", import = "import ", keys = "key ", lazy = "lazy ",
          loaded = "+", not_loaded = "-", plugin = "pkg ", runtime = "rt ",
          require = "mod ", source = "src ", start = "> ", task = "ok ", list = { "*", ">", "+", "-" },
        },
      } or nil,
      checker = { enabled = false },
      change_detection = { notify = false },
      install = { missing = true, colorscheme = { "habamax" } },
      rocks = { enabled = false },
      pkg = { enabled = false },
    })
  end)
  if not ok then
    return fail("Could not configure plugins:\n" .. tostring(err))
  end
  return true
end

return M
