-- Environment patches for external binaries, in one seam (the model is the
-- clipboard pin in options.lua: guard on the filesystem, path as config).
local M = {}

-- Mason skips the Roslyn package and roslyn_ls fails checkhealth when dotnet
-- is missing from PATH; the SDK may live in ~/.dotnet instead. The Roslyn
-- apphost resolves the runtime via DOTNET_ROOT only.
---@param dotnet_home string — directory containing the dotnet SDK
function M.ensure_dotnet(dotnet_home)
  if vim.uv.fs_stat(dotnet_home .. '/dotnet') then
    vim.env.PATH = dotnet_home .. ':' .. vim.env.PATH
    vim.env.DOTNET_ROOT = vim.env.DOTNET_ROOT or dotnet_home
  end
end

return M
