local M = {}
local ansible_sections = { tasks = true, handlers = true, defaults = true, vars = true, meta = true }

function M.helm_chart(path)
  local chart = vim.fs.root(vim.fs.dirname(path), { "Chart.yaml" })
  if chart and (path:sub(#chart + 2):match("^templates/") or path:match("%.tpl$")) then return chart end
end

function M.classify(path, buf)
  path = vim.fs.normalize(path)
  if M.helm_chart(path) then return "helm" end
  if path:match("%.ya?ml$") then
    local basename = vim.fs.basename(path)
    if basename:match("^compose[%.%-].*ya?ml$") or basename:match("^docker%-compose[%.%-].*ya?ml$") then
      return "yaml.docker-compose"
    end
    local section = path:match("/roles/[^/]+/([^/]+)/")
    if ansible_sections[section] or path:match("/playbooks?/") then return "yaml.ansible" end
    for _, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, math.min(200, vim.api.nvim_buf_line_count(buf)), false)) do
      if line:match("^%s*%-?%s*hosts%s*:") then return "yaml.ansible" end
    end
    return "yaml"
  end
  if path:match("%.tpl$") then return "gotmpl" end
end

function M.templated(buf)
  local ft = vim.bo[buf].filetype
  local path = vim.api.nvim_buf_get_name(buf)
  if ft == "helm" or ft == "gotmpl" or ft:find("jinja", 1, true) or path:match("%.j2$") or path:match("%.tpl$") or M.helm_chart(path) then return true end
  if ft:match("^yaml") then
    for _, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, -1, false)) do
      if line:find("{{", 1, true) or line:find("{%", 1, true) or line:find("{#", 1, true) then return true end
    end
  end
  return false
end

function M.setup()
  vim.filetype.add({
    extension = { tofu = "terraform", tfvars = "terraform-vars" },
    pattern = {
      [".*%.ya?ml"] = { M.classify, { priority = 10 } },
      [".*%.tpl"] = { M.classify, { priority = 10 } },
      [".*%.ya?ml%.j2"] = "jinja",
    },
  })
end

return M
