local M = {}

M.parsers = {
  "lua", "vim", "vimdoc", "query", "bash", "python", "go", "gomod", "gowork",
  "hcl", "terraform", "yaml", "helm", "gotmpl", "dockerfile", "json",
  "markdown", "markdown_inline", "javascript",
}

local function installation_paths(languages)
  local root = vim.fs.joinpath(vim.fn.stdpath("data"), "site")
  local paths = { root }
  for _, directory in ipairs({ "parser", "parser-info", "queries" }) do
    paths[#paths + 1] = vim.fs.joinpath(root, directory)
  end
  for _, lang in ipairs(languages) do
    paths[#paths + 1] = vim.fs.joinpath(root, "parser", lang .. ".so")
    paths[#paths + 1] = vim.fs.joinpath(root, "parser-info", lang .. ".revision")
    paths[#paths + 1] = vim.fs.joinpath(root, "queries", lang)
  end
  for _, path in ipairs(paths) do require("config.profile").assert_inside(path) end
  return root
end

function M.prerequisites()
  local missing = {}
  for _, tool in ipairs({ "tree-sitter", "curl", "tar" }) do
    if vim.fn.executable(tool) ~= 1 then missing[#missing + 1] = tool end
  end
  if vim.fn.executable("tree-sitter") == 1 then
    local ok, result = pcall(function() return vim.system({ "tree-sitter", "--version" }, { text = true }):wait(3000) end)
    local major, minor, patch = (ok and result.stdout or ""):match("(%d+)%.(%d+)%.(%d+)")
    if not major or not ok or result.code ~= 0 or vim.version.lt({ tonumber(major), tonumber(minor), tonumber(patch) }, { 0, 26, 1 }) then
      missing[#missing + 1] = "tree-sitter CLI >= 0.26.1"
    end
  end
  local compiler = false
  for _, tool in ipairs({ vim.env.CC or "cc", "cc", "gcc", "clang", "cl", "zig" }) do
    if vim.fn.executable(tool) == 1 then compiler = true end
  end
  if not compiler then missing[#missing + 1] = "C compiler" end
  return missing
end

function M.attach(buf)
  if not vim.api.nvim_buf_is_valid(buf) then return end
  if vim.b[buf].editor_syntax_attached then vim.treesitter.stop(buf) end
  vim.b[buf].editor_syntax_attached = false
  for _, mapping in ipairs(vim.b[buf].editor_syntax_keys or {}) do
    pcall(vim.keymap.del, mapping[1], mapping[2], { buffer = buf })
  end
  vim.b[buf].editor_syntax_keys = {}
  if vim.bo[buf].buftype ~= "" then return end
  -- No parser is a normal state before explicit setup. Keep regex highlighting
  -- and native editing available without warnings or download attempts.
  local ok, parser = pcall(vim.treesitter.get_parser, buf)
  if not ok or not parser then return end
  local started, err = pcall(vim.treesitter.start, buf)
  if not started then
    vim.notify("Tree-sitter highlighting unavailable: " .. tostring(err), vim.log.levels.WARN)
    return
  end
  vim.b[buf].editor_syntax_attached = true
  vim.keymap.set({ "n", "x" }, "<C-Space>", function() vim.treesitter.select("parent", vim.v.count1) end,
    { buffer = buf, desc = "Expand syntax node selection" })
  vim.keymap.set("x", "<BS>", function() vim.treesitter.select("child", vim.v.count1) end,
    { buffer = buf, desc = "Shrink syntax node selection" })
  vim.b[buf].editor_syntax_keys = { { "n", "<C-Space>" }, { "x", "<C-Space>" }, { "x", "<BS>" } }
  if package.loaded["config.textobjects"] then require("config.textobjects").attach(buf) end
end

function M.install(languages, force)
  languages = #languages > 0 and languages or vim.deepcopy(M.parsers)
  local available = require("nvim-treesitter.parsers")
  for _, lang in ipairs(languages) do
    if not available[lang] then
      vim.notify("Unknown parser: " .. lang, vim.log.levels.WARN)
      return
    end
  end
  languages = require("nvim-treesitter.config").norm_languages(languages)
  installation_paths(languages)
  local missing = M.prerequisites()
  if #missing > 0 then
    vim.notify("Parser setup needs: " .. table.concat(missing, ", ") .. ". Install these explicitly, then retry :TSSetup.", vim.log.levels.WARN)
    return
  end
  local task = require("nvim-treesitter").install(languages, { force = force, summary = true, max_jobs = 4 })
  task:await(function(err, success)
    vim.schedule(function()
      if not err and success then
        for _, buf in ipairs(vim.api.nvim_list_bufs()) do
          if vim.api.nvim_buf_is_loaded(buf) then M.attach(buf) end
        end
        vim.notify("Parsers ready. Restart after replacing parsers already loaded in this editor.")
      else
        vim.notify("Some parsers failed to install. See :TSLog, then retry :TSSetup.", vim.log.levels.WARN)
      end
    end)
  end)
  return task
end

function M.setup()
  require("nvim-treesitter").setup({ install_dir = installation_paths({}) })
  vim.treesitter.language.register("bash", { "sh", "zsh" })
  vim.treesitter.language.register("terraform", { "terraform", "terraform-vars" })
  vim.treesitter.language.register("yaml", { "yaml", "yaml.ansible" })
  local group = vim.api.nvim_create_augroup("EditorSyntax", { clear = true })
  vim.api.nvim_create_autocmd("FileType", { group = group, callback = function(event) M.attach(event.buf) end })
  vim.api.nvim_create_user_command("TSSetup", function(args) M.install(args.fargs, args.bang) end, {
    nargs = "*", bang = true, desc = "Explicitly install priority parsers (! rebuilds)",
    complete = function() return require("nvim-treesitter").get_available() end,
  })
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(buf) then M.attach(buf) end
  end
end

return M
