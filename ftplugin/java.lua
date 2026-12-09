-- JDTLS keeps an Eclipse workspace per project. The server JVM is
-- independent of the JDKs used to build those projects.
local data_dir = vim.fn.stdpath 'data'
local jdtls_dir = vim.fs.joinpath(data_dir, 'jdtls', 'eclipse.jdt.ls')
local windows = vim.fn.has 'win32' == 1
local java_name = windows and 'java.exe' or 'java'
local platform_config = windows and 'config_win' or (vim.fn.has 'mac' == 1 and 'config_mac' or 'config_linux')
local launcher_jar = vim.fn.glob(jdtls_dir .. '/plugins/org.eclipse.equinox.launcher_*.jar', false, true)[1]
if not launcher_jar then
  return
end

local server_jdk = vim.env.JDTLS_JAVA_HOME or vim.fs.joinpath(data_dir, 'jdtls', 'jdk-25')
local java_bin = vim.fs.joinpath(server_jdk, 'bin', java_name)
if vim.fn.executable(java_bin) ~= 1 then
  java_bin = 'java'
end

local project_jdk = vim.env.JDTLS_PROJECT_JDK_21 or (windows and 'C:/Program Files/Java/jdk-21' or nil)
local runtimes = {}
if project_jdk and vim.fn.executable(vim.fs.joinpath(project_jdk, 'bin', java_name)) == 1 then
  runtimes = { { name = 'JavaSE-21', path = project_jdk, default = true } }
end

local bufnr = vim.api.nvim_get_current_buf()
local filename = vim.api.nvim_buf_get_name(bufnr)
if filename == '' then
  return
end

local root_dir = vim.fs.root(bufnr, {
  { 'mvnw', 'mvnw.cmd', 'gradlew', 'gradlew.bat', 'settings.gradle', 'settings.gradle.kts' },
  { 'pom.xml', 'build.gradle', 'build.gradle.kts' },
  '.git',
}) or vim.fs.dirname(filename)
root_dir = vim.uv.fs_realpath(root_dir) or vim.fs.normalize(root_dir)
local project_name = vim.fs.basename(root_dir)
local workspace_dir = vim.fs.joinpath(data_dir, 'jdtls-workspaces', project_name .. '-' .. vim.fn.sha256(root_dir):sub(1, 16))

local jdtls = require 'jdtls'
local cmd = {
  java_bin,
  '-Declipse.application=org.eclipse.jdt.ls.core.id1',
  '-Dosgi.bundles.defaultStartLevel=4',
  '-Declipse.product=org.eclipse.jdt.ls.core.product',
  '-Dlog.protocol=true',
  '-Xms1g',
  '--add-modules=ALL-SYSTEM',
  '--add-opens',
  'java.base/java.util=ALL-UNNAMED',
  '--add-opens',
  'java.base/java.lang=ALL-UNNAMED',
  '-jar',
  launcher_jar,
  '-configuration',
  jdtls_dir .. '/' .. platform_config,
  '-data',
  workspace_dir,
}
local lombok_jar = vim.fs.joinpath(data_dir, 'jdtls', 'lombok.jar')
if vim.fn.filereadable(lombok_jar) == 1 then
  -- The JVM must see the agent before the Equinox launcher arguments.
  table.insert(cmd, 2, '-javaagent:' .. lombok_jar)
end

jdtls.start_or_attach {
  cmd = cmd,
  root_dir = root_dir,
  capabilities = require('blink.cmp').get_lsp_capabilities(),
  settings = {
    java = {
      configuration = {
        runtimes = runtimes,
      },
    },
  },
  init_options = {
    bundles = {}, -- Add java-debug, vscode-java-test or Quarkus extension jars here if needed.
  },
}
