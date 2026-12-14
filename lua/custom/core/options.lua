-- Leader keys must be configured before plugins are loaded.
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

vim.opt.tabstop = 4
vim.opt.shiftwidth = 4

vim.g.have_nerd_font = true

vim.o.number = true
vim.o.relativenumber = true
vim.o.mouse = 'a'
vim.o.showmode = false
-- WSLg sets DISPLAY, so the built-in detection prefers xclip over win32yank;
-- xclip targets the XWayland clipboard and hangs/never reaches Windows.
-- Pinned only on WSL: elsewhere the built-in detection (xclip/pbcopy/native) is fine.
if vim.fn.has 'wsl' == 1 and vim.fn.executable 'win32yank.exe' == 1 then
  vim.g.clipboard = {
    name = 'win32yank',
    copy = { ['+'] = 'win32yank.exe -i --crlf', ['*'] = 'win32yank.exe -i --crlf' },
    paste = { ['+'] = 'win32yank.exe -o --lf', ['*'] = 'win32yank.exe -o --lf' },
    cache_enabled = 0,
  }
end
vim.o.clipboard = 'unnamedplus'
vim.o.breakindent = true
vim.o.undofile = true
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.signcolumn = 'yes'
vim.o.updatetime = 250
vim.o.timeoutlen = 300
vim.o.splitright = true
vim.o.splitbelow = true
vim.o.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }
vim.o.inccommand = 'split'
vim.o.cursorline = true
vim.o.wrap = false
vim.o.scrolloff = 15
vim.o.confirm = true

vim.opt.fixeol = false
vim.opt.colorcolumn = '120'
vim.o.foldmethod = 'indent'
vim.o.foldenable = false
vim.o.foldlevel = 99

require('custom.core.settings').apply()
