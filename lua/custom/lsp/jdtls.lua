-- Pure resolution of jdtls launch arguments: deterministic from its inputs,
-- testable without Neovim buffers. Environment resolution (executables, env
-- vars, stdpath) stays in ftplugin/java.lua.
local M = {}

--- Per-project Eclipse workspace: data/jdtls-workspaces/<basename>-<sha16(root)>.
---@param data_dir string
---@param root_dir string
function M.workspace_dir(data_dir, root_dir)
  return vim.fs.joinpath(data_dir, 'jdtls-workspaces', vim.fs.basename(root_dir) .. '-' .. vim.fn.sha256(root_dir):sub(1, 16))
end

--- Assemble the jdtls `cmd` table. The JVM must see the lombok agent before
--- the Equinox launcher arguments.
---@param opts { java_bin: string, launcher_jar: string, config_dir: string, workspace_dir: string, lombok_jar: string|nil }
function M.resolve_cmd(opts)
  local cmd = {
    opts.java_bin,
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
    opts.launcher_jar,
    '-configuration',
    opts.config_dir,
    '-data',
    opts.workspace_dir,
  }
  if opts.lombok_jar and vim.fn.filereadable(opts.lombok_jar) == 1 then
    table.insert(cmd, 2, '-javaagent:' .. opts.lombok_jar)
  end
  return cmd
end

return M
