local M = {}

local selections = {
  ["a="] = "@assignment.outer", ["i="] = "@assignment.inner", ["l="] = "@assignment.lhs", ["r="] = "@assignment.rhs",
  ["a:"] = "@property.outer", ["i:"] = "@property.inner", ["l:"] = "@property.lhs", ["r:"] = "@property.rhs",
  aa = "@parameter.outer", ia = "@parameter.inner", ai = "@conditional.outer", ii = "@conditional.inner",
  al = "@loop.outer", il = "@loop.inner", af = "@call.outer", ["if"] = "@call.inner",
  am = "@function.outer", im = "@function.inner", ac = "@class.outer", ic = "@class.inner",
}
local objects = { f = "@call.outer", m = "@function.outer", c = "@class.outer", i = "@conditional.outer", l = "@loop.outer" }

function M.attach(buf)
  local function map(modes, key, action, description)
    vim.keymap.set(modes, key, action, { buffer = buf, desc = description })
    local tracked = vim.b[buf].editor_syntax_keys or {}
    for _, mode in ipairs(type(modes) == "table" and modes or { modes }) do
      tracked[#tracked + 1] = { mode, key }
    end
    vim.b[buf].editor_syntax_keys = tracked
  end
  for key, capture in pairs(selections) do
    map({ "x", "o" }, key, function()
      require("nvim-treesitter-textobjects.select").select_textobject(capture, "textobjects")
    end, "Select " .. capture)
  end
  for key, capture in pairs({ a = "@parameter.inner", [":"] = "@property.outer", m = "@function.outer" }) do
    map("n", "<leader>n" .. key, function() require("nvim-treesitter-textobjects.swap").swap_next(capture) end, "Swap next " .. capture)
    map("n", "<leader>p" .. key, function() require("nvim-treesitter-textobjects.swap").swap_previous(capture) end, "Swap previous " .. capture)
  end
  for key, capture in pairs(objects) do
    for prefix, direction in pairs({ ["]"] = "next", ["["] = "previous" }) do
      for _, boundary in ipairs({ "start", "end" }) do
        local lhs = prefix .. (boundary == "start" and key or key:upper())
        map({ "n", "x", "o" }, lhs, function()
          -- Fugitive's conflict keys use ]c after diffget. Preserve native
          -- diff navigation when the same class-motion keys are in a diff.
          if key == "c" and boundary == "start" and vim.wo.diff then
            vim.cmd.normal({ vim.v.count1 .. lhs, bang = true })
            return
          end
          require("nvim-treesitter-textobjects.move")["goto_" .. direction .. "_" .. boundary](capture, "textobjects")
        end, direction .. " " .. capture .. " " .. boundary)
      end
    end
  end
  for key, query in pairs({ ["]s"] = { "@local.scope", "locals" }, ["]z"] = { "@fold", "folds" } }) do
    map({ "n", "x", "o" }, key, function()
      require("nvim-treesitter-textobjects.move").goto_next_start(query[1], query[2])
    end, "Next " .. query[2])
  end
end

function M.setup()
  require("nvim-treesitter-textobjects").setup({ select = { lookahead = true }, move = { set_jumps = true } })
  local repeat_move = require("nvim-treesitter-textobjects.repeatable_move")
  local function repeat_motion(reverse)
    if repeat_move.last_move and type(repeat_move.last_move.func) == "function" then
      local ok, parser = pcall(vim.treesitter.get_parser)
      if not ok or not parser then return end
    end
    if reverse then repeat_move.repeat_last_move_opposite() else repeat_move.repeat_last_move() end
  end
  vim.keymap.set({ "n", "x", "o" }, ";", function() repeat_motion(false) end, { desc = "Repeat last syntax or character motion" })
  vim.keymap.set({ "n", "x", "o" }, ",", function() repeat_motion(true) end, { desc = "Reverse last syntax or character motion" })
  for _, key in ipairs({ "f", "F", "t", "T" }) do
    vim.keymap.set({ "n", "x", "o" }, key, repeat_move["builtin_" .. key .. "_expr"], { expr = true, desc = "Find character with repeat support" })
  end
  -- Reapply after native ftplugins, using buffer mappings instead of disabling
  -- unrelated filetype mappings globally.
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(buf) then require("config.syntax").attach(buf) end
  end
end

return M
