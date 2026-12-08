local prettier = { 'prettier' }

return {
  'stevearc/conform.nvim',
  event = 'BufWritePre',
  cmd = 'ConformInfo',
  keys = {
    {
      '<leader>lf',
      function()
        require('custom.format').format()
      end,
      mode = { 'n', 'v' },
      desc = '[F]ormat buffer/selection',
    },
  },
  opts = {
    notify_on_error = false,
    format_on_save = function(bufnr)
      -- Apply ESLint code fixes on every save before running a formatter.
      if #vim.lsp.get_clients { bufnr = bufnr, name = 'eslint' } > 0 and vim.fn.exists ':LspEslintFixAll' == 2 then
        vim.cmd.LspEslintFixAll()
      end

      local filetype = vim.bo[bufnr].filetype
      if vim.g.autoformat == false or vim.b[bufnr].autoformat == false or filetype == 'c' or filetype == 'cpp' then
        return nil
      end
      return { timeout_ms = 500, lsp_format = 'fallback' }
    end,
    formatters = {
      -- Conform passes the real file path for Prettier's config and parser
      -- discovery, and uses its built-in range arguments for selections.
      prettier = { prepend_args = { '--print-width=120', '--single-quote' } },
    },
    formatters_by_ft = {
      astro = function(bufnr)
        local plugin = vim.fs.root(bufnr, 'node_modules/prettier-plugin-astro/package.json')
        return plugin and prettier or {}
      end,
      css = prettier,
      graphql = prettier,
      handlebars = prettier,
      html = prettier,
      htmlangular = prettier,
      javascript = prettier,
      javascriptreact = prettier,
      json = prettier,
      jsonc = prettier,
      less = prettier,
      lua = { 'stylua' },
      markdown = prettier,
      scss = prettier,
      typescript = prettier,
      typescriptreact = prettier,
      yaml = prettier,
    },
  },
}
