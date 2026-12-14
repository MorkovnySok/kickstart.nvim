return {
  'nvim-tree/nvim-tree.lua',
  version = '*',
  lazy = false,
  keys = {
    { '<leader>ew', ':NvimTreeToggle<CR>', desc = 'Open tree' },
    { '<leader>ef', ':NvimTreeFindFile<CR>', desc = 'Find file in a tree' },
  },
  dependencies = {
    'nvim-tree/nvim-web-devicons',
  },
  config = function()
    require('nvim-tree').setup {
      view = { adaptive_size = true, relativenumber = true },
    }
  end,
}
