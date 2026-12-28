return {
  server = "lua_ls",
  command = "lua-language-server",
  args = {},
  filetypes = { "lua" },
  roots = { ".luarc.json", ".luarc.jsonc", ".luacheckrc", ".stylua.toml", "stylua.toml", ".git" },
  packages = { "lua-language-server", "stylua" },
  before_init = function(_, config)
    local workspace = vim.uv.fs_realpath(config.root_dir)
    local checkout = vim.uv.fs_realpath(vim.fn.stdpath("config"))
    if not workspace or workspace ~= checkout then return end

    config.settings = vim.tbl_deep_extend("force", config.settings or {}, {
      Lua = {
        runtime = { version = "LuaJIT", path = { "?.lua", "?/init.lua", "lua/?.lua", "lua/?/init.lua" } },
        workspace = {
          library = { vim.env.VIMRUNTIME },
          checkThirdParty = false,
          ignoreDir = { ".profile", ".audit-work" },
        },
      },
    })
  end,
}
