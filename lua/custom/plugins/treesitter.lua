return {
  'nvim-treesitter/nvim-treesitter',
  lazy = false, -- the plugin does not support lazy-loading
  build = ':TSUpdate',
  config = function()
    local parsers = {
      'angular',
      'astro',
      'typescript',
      'tsx',
      'javascript',
      'c_sharp',
      'bash',
      'css',
      'diff',
      'html',
      'json',
      'lua',
      'luadoc',
      'markdown',
      'markdown_inline',
      'query',
      'scss',
      'svelte',
      'vue',
      'vim',
      'vimdoc',
      'yaml',
    }

    local ts_ok, ts = pcall(require, 'nvim-treesitter')

    if ts_ok and ts.install then
      -- nvim-treesitter main rewrite (nvim 0.12+): parsers are neither
      -- auto-installed nor auto-enabled, so install and start explicitly.
      vim.env.CC = 'gcc' -- tree-sitter build picks MSVC cl.exe on Windows by default
      ts.install(parsers)

      vim.api.nvim_create_autocmd('FileType', {
        pattern = {
          'astro',
          'css',
          'cs',
          'csharp',
          'diff',
          'gitdiff',
          'help',
          'html',
          'htmlangular',
          'javascript',
          'javascriptreact',
          'jsx',
          'json',
          'jsonc',
          'lua',
          'luadoc',
          'markdown',
          'query',
          'scss',
          'sh',
          'svelte',
          'typescript',
          'typescript.tsx',
          'typescriptreact',
          'vim',
          'vue',
          'yaml',
        },
        callback = function(args)
          if pcall(vim.treesitter.start) then
            vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })
      return
    end

    -- legacy API (master branch, nvim 0.11): keep the previous behavior
    require('nvim-treesitter.configs').setup {
      ensure_installed = {
        'angular',
        'astro',
        'typescript',
        'tsx',
        'javascript',
        'c_sharp',
        'bash',
        'css',
        'diff',
        'html',
        'json',
        'lua',
        'luadoc',
        'markdown',
        'markdown_inline',
        'query',
        'scss',
        'vim',
        'vimdoc',
        'yaml',
      },
      auto_install = true,
      highlight = {
        enable = true,
        additional_vim_regex_highlighting = { 'ruby' },
        disable = { 'csv', 'tsv' },
      },
      indent = { enable = true, disable = { 'ruby' } },
    }
  end,
}
