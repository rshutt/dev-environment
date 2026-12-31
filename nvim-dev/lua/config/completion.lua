local plain = require("config.appearance").plain_fonts

local M = {}

function M.jump(direction, fallback)
  local snippets = require("luasnip")
  if snippets.locally_jumpable(direction) then
    snippets.jump(direction)
  else
    fallback()
  end
end

function M.setup()
  local cmp = require("cmp")
  local snippets = require("luasnip")
  snippets.config.setup({ history = false, region_check_events = "CursorMoved,CursorMovedI", delete_check_events = "TextChanged,TextChangedI" })
  require("luasnip.loaders.from_vscode").lazy_load()

  cmp.setup({
    completion = { completeopt = "menu,menuone,preview,noselect" },
    preselect = cmp.PreselectMode.None,
    snippet = { expand = function(args) snippets.lsp_expand(args.body) end },
    mapping = cmp.mapping.preset.insert({
      ["<C-k>"] = cmp.mapping.select_prev_item(),
      ["<C-j>"] = cmp.mapping.select_next_item(),
      ["<C-b>"] = cmp.mapping.scroll_docs(-4),
      ["<C-f>"] = cmp.mapping.scroll_docs(4),
      ["<C-Space>"] = cmp.mapping.complete(),
      ["<C-e>"] = cmp.mapping.abort(),
      ["<CR>"] = cmp.mapping.confirm({ select = false }),
      ["<Tab>"] = cmp.mapping(function(fallback) M.jump(1, fallback) end, { "i", "s" }),
      ["<S-Tab>"] = cmp.mapping(function(fallback) M.jump(-1, fallback) end, { "i", "s" }),
    }),
    sources = cmp.config.sources({
      { name = "nvim_lsp" },
      { name = "luasnip" },
      { name = "buffer" },
      { name = "path" },
    }),
    formatting = { format = require("lspkind").cmp_format({ mode = plain and "text" or nil, maxwidth = 50, ellipsis_char = "..." }) },
  })
  cmp.event:on("confirm_done", require("nvim-autopairs.completion.cmp").on_confirm_done())
  -- Advertise snippet/completion support to future explicitly enabled servers;
  -- this does not install or start a language server.
  vim.lsp.config("*", { capabilities = require("cmp_nvim_lsp").default_capabilities() })
  require("config.completion_stats").setup(cmp)

  vim.api.nvim_create_user_command("CompletionBuildRegex", function()
    if vim.fn.executable("make") ~= 1 then
      vim.notify("LuaSnip regex transformations require make and a C compiler.", vim.log.levels.WARN)
      return
    end
    local directory = require("lazy.core.config").plugins.LuaSnip.dir
    vim.notify("Building optional LuaSnip regex support…")
    vim.system({ "make", "install_jsregexp" }, { cwd = directory, text = true }, function(result)
      vim.schedule(function()
        vim.notify(result.code == 0 and "LuaSnip regex support built. Restart Neovim." or
          "LuaSnip regex build failed: " .. (result.stderr or ""),
          result.code == 0 and vim.log.levels.INFO or vim.log.levels.WARN)
      end)
    end)
  end, { desc = "Build optional LuaSnip regex transformations" })
end

return M
