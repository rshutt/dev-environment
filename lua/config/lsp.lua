local M = {}

function M.restart(buf)
  buf = buf or vim.api.nvim_get_current_buf()
  local clients = vim.lsp.get_clients({ bufnr = buf })
  for _, client in ipairs(clients) do
    local config, buffers = vim.deepcopy(client.config), vim.tbl_keys(client.attached_buffers)
    client:stop()
    local attempts = 0
    local function start()
      attempts = attempts + 1
      if not client:is_stopped() then
        if attempts == 40 then client:stop(true) end
        if attempts > 60 then vim.notify("Language server did not stop: " .. client.name, vim.log.levels.WARN); return end
        vim.defer_fn(start, 50); return
      end
      for _, buffer in ipairs(buffers) do
        if vim.api.nvim_buf_is_valid(buffer) then vim.lsp.start(config, { bufnr = buffer }) end
      end
    end
    vim.defer_fn(start, 50)
  end
end

function M.attach(buf)
  local function map(mode, lhs, rhs, desc) vim.keymap.set(mode, lhs, rhs, { buffer = buf, silent = true, desc = desc }) end
  map("n", "gD", vim.lsp.buf.declaration, "Go to declaration")
  map("n", "gd", vim.lsp.buf.definition, "Go to definition")
  map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, "Code actions")
  map("n", "<leader>rn", vim.lsp.buf.rename, "Rename symbol")
  map("n", "K", vim.lsp.buf.hover, "Hover documentation")
  map("n", "<leader>rs", function() M.restart(buf) end, "Restart attached language servers")
end

function M.setup()
  local tools = require("config.tools")
  local group = vim.api.nvim_create_augroup("EditorLsp", { clear = true })
  vim.api.nvim_create_autocmd("LspAttach", { group = group, callback = function(event)
    local client = event.data and vim.lsp.get_client_by_id(event.data.client_id)
    if client then
      client.server_capabilities.documentFormattingProvider = false
      client.server_capabilities.documentRangeFormattingProvider = false
    end
    M.attach(event.buf)
  end })
  for _, specification in ipairs(require("languages").servers()) do
    local spec = specification
    vim.lsp.config(spec.server, {
      filetypes = spec.filetypes,
      capabilities = vim.tbl_deep_extend("force", require("cmp_nvim_lsp").default_capabilities(),
        vim.lsp.config[spec.server].capabilities or {}),
      settings = spec.settings,
      init_options = spec.init_options,
      on_attach = spec.on_attach,
      root_dir = function(buf, on_dir)
        local filename = vim.api.nvim_buf_get_name(buf)
        if filename == "" then return end
        local root = spec.root and spec.root(filename) or vim.fs.root(filename, spec.roots)
        if spec.require_root and not root then return end
        root = root or vim.fs.dirname(filename)
        if tools.resolve(spec.command, root) then on_dir(root) end
      end,
      cmd = function(dispatchers, config)
        local executable = assert(tools.resolve(spec.command, config.root_dir), spec.command .. " disappeared")
        local command = { executable }
        local args = type(spec.args) == "function" and spec.args(config.root_dir) or spec.args
        vim.list_extend(command, args)
        return vim.lsp.rpc.start(command, dispatchers, { cwd = config.root_dir, env = tools.environment(config.root_dir) })
      end,
      before_init = function(params, config)
        if spec.server == "terraformls" then
          local executable = tools.terraform(config.root_dir)
          if executable then
            params.initializationOptions = vim.tbl_deep_extend("force", params.initializationOptions or {}, { terraform = { path = executable } })
          end
        elseif spec.server == "ansiblels" then
          local ansible = tools.resolve("ansible", config.root_dir)
          local python = tools.resolve("python3", config.root_dir)
          if ansible and vim.fn.executable(vim.fs.joinpath(vim.fs.dirname(ansible), "python3")) == 1 then
            python = vim.fs.joinpath(vim.fs.dirname(ansible), "python3")
          end
          config.settings = vim.tbl_deep_extend("force", config.settings or {}, { ansible = {
            ansible = { path = ansible or "ansible" }, python = { interpreterPath = python or "python3" },
          } })
        elseif spec.server == "helm_ls" then
          local yaml = tools.resolve("yaml-language-server", config.root_dir)
          if yaml then config.settings = { ["helm-ls"] = { yamlls = { path = yaml } } } end
        end
        if spec.before_init then spec.before_init(params, config, tools) end
      end,
    })
    vim.lsp.enable(spec.server)
  end
end

return M
