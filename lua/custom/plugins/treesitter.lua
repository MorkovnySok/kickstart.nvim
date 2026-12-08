return {
  'nvim-treesitter/nvim-treesitter',
  lazy = false, -- the plugin does not support lazy-loading
  build = ':TSUpdate',
  config = function()
    -- Single source of truth: parser -> filetypes it should be started for.
    -- Install list (new API), legacy ensure_installed and the FileType
    -- autocmd below are derived from it: adding a parser is a one-line change.
    local lang_fts = {
      angular = { 'htmlangular' },
      astro = { 'astro' },
      typescript = { 'typescript' },
      tsx = { 'typescriptreact', 'typescript.tsx', 'jsx', 'javascriptreact' },
      javascript = { 'javascript' },
      c_sharp = { 'cs', 'csharp' },
      bash = { 'sh' },
      css = { 'css' },
      diff = { 'diff', 'gitdiff' },
      html = { 'html' },
      json = { 'json', 'jsonc' },
      lua = { 'lua' },
      luadoc = { 'luadoc' },
      markdown = { 'markdown' },
      markdown_inline = {}, -- injected from markdown, no filetype of its own
      query = { 'query' },
      scss = { 'scss' },
      svelte = { 'svelte' },
      vue = { 'vue' },
      vim = { 'vim' },
      vimdoc = { 'help' },
      yaml = { 'yaml' },
      java = { 'java' },
    }
    local parsers = vim.tbl_keys(lang_fts)

    local ft_to_lang = {}
    for lang, fts in pairs(lang_fts) do
      for _, ft in ipairs(fts) do
        ft_to_lang[ft] = lang
      end
    end

    local ts_ok, ts = pcall(require, 'nvim-treesitter')

    if ts_ok and ts.install then
      -- nvim-treesitter main rewrite (nvim 0.12+): parsers are neither
      -- auto-installed nor auto-enabled, so install the list at startup and
      -- start per filetype in the autocmd below (missing ones on demand).
      vim.env.CC = 'gcc' -- tree-sitter build picks MSVC cl.exe on Windows by default
      ts.install(parsers)

      vim.api.nvim_create_autocmd('FileType', {
        callback = function(args)
          local lang = ft_to_lang[args.match] or vim.treesitter.language.get_lang(args.match) or args.match
          if pcall(vim.treesitter.start, args.buf, lang) then
            vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          elseif vim.list_contains(ts.get_available(), lang) then
            ts.install { lang } -- async: the parser will be ready for the next open
          end
        end,
      })
      return
    end

    -- legacy API (master branch, nvim 0.11): keep the previous behavior
    require('nvim-treesitter.configs').setup {
      ensure_installed = parsers,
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
