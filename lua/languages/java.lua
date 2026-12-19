return {
  server = "jdtls",
  command = "jdtls",
  filetypes = { "java" },
  roots = { "pom.xml", "build.gradle", "build.gradle.kts", "build.xml", ".git" },
  root = function(filename)
    return vim.fs.root(filename, { "mvnw", "gradlew", "settings.gradle", "settings.gradle.kts" })
  end,
  args = function(root)
    local identity = vim.uv.fs_realpath(root) or root
    local workspace = vim.fs.joinpath(vim.fn.stdpath("cache"), "jdtls", vim.fn.sha256(identity))
    require("config.profile").assert_inside(workspace)
    vim.fn.mkdir(workspace, "p")
    local args = { "-data", workspace }
    for argument in (vim.env.JDTLS_JVM_ARGS or ""):gmatch("%S+") do
      args[#args + 1] = "--jvm-arg=" .. argument
    end
    return args
  end,
  packages = { "jdtls", "google-java-format" },
}
