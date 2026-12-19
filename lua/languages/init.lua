local M = {}
M.names = { "terraform", "yaml", "helm", "bash", "ansible", "python", "go", "docker", "json", "lua", "markdown", "java", "c" }
function M.all()
  local result = {}
  for _, name in ipairs(M.names) do result[name] = require("languages." .. name) end
  return result
end
function M.servers()
  local result = {}
  for _, name in ipairs(M.names) do
    local group = require("languages." .. name)
    if group.servers then vim.list_extend(result, group.servers)
    else result[#result + 1] = group end
  end
  return result
end
return M
