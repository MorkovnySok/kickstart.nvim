if vim.fn.has 'nvim-0.12' ~= 1 then
  error 'This configuration requires Neovim 0.12.0 or newer.'
end

require 'custom.core.options'
require 'custom.core.langmap'
require 'custom.core.keymaps'
require 'custom.core.autocmds'

-- [[ Install `lazy.nvim` plugin manager ]]
--    See `:help lazy.nvim.txt` or https://github.com/folke/lazy.nvim for more info
local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not vim.uv.fs_stat(lazypath) then
  local lockfile = vim.fn.stdpath 'config' .. '/lazy-lock.json'
  local lock = vim.fn.filereadable(lockfile) == 1 and vim.json.decode(vim.fn.readblob(lockfile)) or {}
  local revision = vim.tbl_get(lock, 'lazy.nvim', 'commit')
  local staging = lazypath .. '-' .. vim.fn.getpid()
  local lazyrepo = 'https://github.com/folke/lazy.nvim.git'

  local out = vim.fn.system { 'git', 'clone', '--filter=blob:none', '--branch=stable', lazyrepo, staging }
  if vim.v.shell_error == 0 and revision then
    out = vim.fn.system { 'git', '-C', staging, 'checkout', '--detach', revision }
  end
  if vim.v.shell_error ~= 0 then
    vim.fn.delete(staging, 'rf')
    error('Error bootstrapping lazy.nvim:\n' .. out)
  end

  local moved, err = vim.uv.fs_rename(staging, lazypath)
  if not moved then
    vim.fn.delete(staging, 'rf')
    if not vim.uv.fs_stat(lazypath) then
      error('Error installing lazy.nvim: ' .. err)
    end
  end
end

---@type vim.Option
local rtp = vim.opt.rtp
rtp:prepend(lazypath)

-- [[ Configure and install plugins ]]
--
--  To check the current status of your plugins, run
--    :Lazy
--
--  You can press `?` in this menu for help. Use `:q` to close the window
--
--  To update plugins you can run
--    :Lazy update
--
-- NOTE: Here is where you install your plugins.
require('lazy').setup({
  'NMAC427/guess-indent.nvim',
  { import = 'custom.plugins' },
  { import = 'custom.plugins.work' },
}, {
  ui = {
    -- If you are using a Nerd Font: set icons to an empty table which will use the
    -- default lazy.nvim defined Nerd Font icons, otherwise define a unicode icons table
    icons = vim.g.have_nerd_font and {} or {
      cmd = '⌘',
      config = '🛠',
      event = '📅',
      ft = '📂',
      init = '⚙',
      keys = '🗝',
      plugin = '🔌',
      runtime = '💻',
      require = '🌙',
      source = '📄',
      start = '🚀',
      task = '📌',
      lazy = '💤 ',
    },
  },
})

pcall(function()
  require('custom.adinsure').setup()
  require('custom.adinsure.keymaps').setup()
end)

-- The line beneath this is called `modeline`. See `:help modeline`
-- vim: ts=2 sts=2 sw=2 et
