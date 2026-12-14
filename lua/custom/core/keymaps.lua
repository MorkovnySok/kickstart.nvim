local map = vim.keymap.set
local utils = require 'utils'

-- core
map('n', '<Esc>', '<cmd>nohlsearch<CR>')
map('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })
map('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

-- editing / motions
map('n', '<leader>ll', 'a<Esc>:%!dos2unix<CR>gi<Esc>', { desc = 'Convert CRLF to LF' })

map('n', '<leader>fd', function()
  local path = vim.fn.expand '%:p:h:t'
  vim.fn.setreg('+', path)
  print('Copied to clipboard: ' .. path)
end, { desc = 'Copy [F]ile [D]irectory to clipboard' })

map('n', '+', '<C-a>')
map('n', '-', '<C-x>')
map('v', '+', '<C-a>gv', { desc = 'Increment numbers' })
map('v', '-', '<C-x>gv', { desc = 'Decrement numbers' })
map('n', '<C-d>', '<C-d>zz')
map('n', '<C-u>', '<C-u>zz')
map('n', 'n', 'nzzzv')
map('n', 'N', 'Nzzzv')
map('n', '<leader>ih', '<C-w>|<C-w>_', { desc = 'Maximize buffer' })

map('x', '<leader>p', '"_dP')
map('i', '<C-c>', '<Esc>')

-- tmux-like window resize (see utils.resize)
map('n', '<C-Left>', function()
  utils.resize(true, -5)
end)
map('n', '<C-Right>', function()
  utils.resize(true, 5)
end)
map('n', '<C-Up>', function()
  utils.resize(false, -5)
end)
map('n', '<C-Down>', function()
  utils.resize(false, 5)
end)

-- terminal stuff
map('t', '<Esc>', '<C-\\><C-n>', { desc = 'Normal mode in terminal', noremap = true })

-- Enable Ctrl+hjkl movements in Insert mode
map('i', '<C-h>', '<Left>', { desc = 'Move left in insert mode' })
map('i', '<C-j>', '<Down>', { desc = 'Move down in insert mode' })
map('i', '<C-k>', '<Up>', { desc = 'Move up in insert mode' })
map('i', '<C-l>', '<Right>', { desc = 'Move right in insert mode' })

-- diagnostics
map('n', '[d', function()
  vim.diagnostic.jump { count = -1 }
end, { desc = 'Jump to previous diagnostic' })
map('n', ']d', function()
  vim.diagnostic.jump { count = 1 }
end, { desc = 'Jump to next diagnostic' })

-- files: open / copy with external tools
map('n', '<leader>fc', ':silent !code %<CR>', { desc = '[F]ile Open in Vs[C]ode', silent = true })
map('n', '<leader>fy', ':let @+ = expand("%")<CR>', { desc = 'Yank File name to clip', silent = true })
map('n', '<leader>fo', function()
  utils.do_on_file(function(path)
    vim.system { 'wslview', path }
  end)
end, { desc = '[F]ile [O]pen with wslview', silent = true })
map('n', '<leader>fe', ':silent !wslview %:p:h<CR>', { desc = '[F]ile Open with [E]xplorer', silent = true })
map('n', '<leader>ex', ':silent !explorer "%:p:h"<CR>', { desc = 'Open in Windows [E]xplorer', silent = true })
