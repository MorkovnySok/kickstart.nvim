-- Java: eclipse.jdt.ls (jdtls) via nvim-jdtls. Not lspconfig: jdtls is stateful
-- (a workspace dir per project) and is started per project, not per server.
-- Quarkus Java code works out of the box; quarkus.* properties completion would
-- need the Quarkus LS jar added to init_options.bundles below.
-- jdtls 1.58+ bundles declare osgi.ee=JavaSE 25 and die on older JVMs, so a
-- portable Temurin 25 lives in stdpath('data')/jdtls/jdk-25 — same pattern as
-- VS Code's redhat.java bundling its own JRE. Falls back to PATH java.
local jdtls_dir = vim.fn.stdpath('data') .. '/jdtls/eclipse.jdt.ls'
local platform_config = vim.fn.has('win32') == 1 and 'config_win' or 'config_linux'
local java_bin = vim.fn.stdpath('data') .. '/jdtls/jdk-25/bin/java.exe'
if vim.fn.filereadable(java_bin) == 0 then
  java_bin = 'java'
end
-- Project JDKs jdt.ls compiles/runs the project with (not the JVM running the
-- LS itself); on WSL the path differs — add it there when Java LSP is set up.
local runtimes = {}
if vim.fn.has('win32') == 1 then
  runtimes = {
    { name = 'JavaSE-21', path = 'C:/Program Files/Java/jdk-21', default = true },
  }
end
local launcher_jar = vim.split(vim.fn.glob(jdtls_dir .. '/plugins/org.eclipse.equinox.launcher_*.jar'), '\n')[1]
if launcher_jar == '' then
  return -- eclipse.jdt.ls is not installed here (e.g. a fresh clone): extract it to stdpath('data')/jdtls/
end

-- nvim may open a java file before VimEnter, when blink.cmp (event = 'VimEnter')
-- is not loaded yet; force-load it so completion capabilities are negotiated.
require('lazy').load { plugins = { 'blink.cmp' } }
local jdtls = require('jdtls')

local root_dir = jdtls.setup.find_root({ '.git', 'mvnw', 'pom.xml', 'build.gradle' })
  or vim.fs.dirname(vim.api.nvim_buf_get_name(0))
local workspace_dir = vim.fn.stdpath('data') .. '/jdtls-workspaces/' .. vim.fn.fnamemodify(root_dir, ':p:h:t')

-- jdtls has no Lombok support built in: without a lombok javaagent the LS
-- doesn't do annotation processing, so @Slf4j's log and @Builder's .build()
-- come out as unknown symbols. Jar lives in stdpath('data')/jdtls/lombok.jar.
local lombok_jar = vim.fn.stdpath('data') .. '/jdtls/lombok.jar'
local cmd = {
  java_bin,
  '-Declipse.application=org.eclipse.jdt.ls.core.id1',
  '-Dosgi.bundles.defaultStartLevel=4',
  '-Declipse.product=org.eclipse.jdt.ls.core.product',
  '-Dlog.protocol=true',
  '-Xms1g',
  '--add-modules=ALL-SYSTEM',
  '--add-opens', 'java.base/java.util=ALL-UNNAMED',
  '--add-opens', 'java.base/java.lang=ALL-UNNAMED',
  '-jar', launcher_jar,
  '-configuration', jdtls_dir .. '/' .. platform_config,
  '-data', workspace_dir,
}
if vim.fn.filereadable(lombok_jar) == 1 then
  table.insert(cmd, '--jvm-arg=-javaagent:' .. lombok_jar)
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
    bundles = {}, -- java-debug / vscode-java-test / quarkus-ls jars go here for DAP and properties completion
  },
}
