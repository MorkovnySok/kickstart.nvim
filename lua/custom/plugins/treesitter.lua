return {
  'nvim-treesitter/nvim-treesitter',
  branch = 'main',
  lazy = false, -- the plugin does not support lazy-loading
  build = ':TSUpdate',
  config = function()
    local ts = require 'nvim-treesitter'
    local install_dir = vim.fs.joinpath(vim.fn.stdpath 'data', 'site')
    -- Ensure a fresh profile can find parsers installed later in this session.
    if not vim.uv.fs_stat(install_dir) then
      vim.fn.mkdir(install_dir, 'p')
      ts.setup { install_dir = install_dir }
    end

    -- Map filetypes that differ from their parser names. Markdown installs
    -- its markdown_inline dependency through nvim-treesitter.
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
    for lang, filetypes in pairs(lang_fts) do
      if #filetypes > 0 then
        vim.treesitter.language.register(lang, filetypes)
      end
    end

    local available
    local attempted = {}
    local pending = {}
    local indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"

    local function attach(bufnr, filetype, lang)
      if not vim.api.nvim_buf_is_loaded(bufnr) or vim.bo[bufnr].filetype ~= filetype then
        return
      end
      if not pcall(vim.treesitter.start, bufnr, lang) then
        return
      end
      local ok, query = pcall(vim.treesitter.query.get, lang, 'indents')
      if ok and query and vim.bo[bufnr].indentexpr ~= indentexpr then
        vim.bo[bufnr].indentexpr = indentexpr
        local undo = vim.b[bufnr].undo_indent
        vim.b[bufnr].undo_indent = (undo and undo .. ' | ' or '') .. 'setlocal indentexpr<'
      end
    end

    vim.api.nvim_create_autocmd('FileType', {
      group = vim.api.nvim_create_augroup('custom-treesitter', { clear = true }),
      callback = function(event)
        local bufnr, filetype = event.buf, event.match
        local lang = vim.treesitter.language.get_lang(filetype)
        if not lang then
          return
        end

        if pending[lang] then
          pending[lang][bufnr] = filetype
          return
        end

        if not available then
          available = {}
          for _, parser in ipairs(ts.get_available()) do
            available[parser] = true
          end
          for _, parser in ipairs(ts.get_available(4)) do
            available[parser] = nil
          end
        end

        if
          attempted[lang]
          or not available[lang]
          or vim.fn.executable 'tree-sitter' ~= 1
          or vim.tbl_contains(ts.get_installed 'parsers', lang)
        then
          attach(bufnr, filetype, lang)
          return
        end

        -- Share one install between buffers opened during the download. A
        -- failed install can be retried with :TSInstall or on the next launch.
        attempted[lang] = true
        pending[lang] = { [bufnr] = filetype }
        ts.install(lang):await(function()
          vim.schedule(function()
            local buffers = pending[lang]
            pending[lang] = nil
            for buf, ft in pairs(buffers) do
              attach(buf, ft, lang)
            end
          end)
        end)
      end,
    })
  end,
}
