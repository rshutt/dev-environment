local M = {}
M.names = { "terraform", "yaml", "helm", "bash", "ansible" }
function M.all()
  local result = {}
  for _, name in ipairs(M.names) do result[name] = require("languages." .. name) end
  return result
end
return M
