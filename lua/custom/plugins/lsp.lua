local tools = require 'custom.core.tools'

local function setup_buffer_behavior()
  local group = vim.api.nvim_create_augroup('custom-lsp', { clear = true })
  local highlights = vim.api.nvim_create_augroup('custom-lsp-highlight', { clear = true })
  local methods = vim.lsp.protocol.Methods
  local settings = require 'custom.core.settings'

  vim.api.nvim_create_autocmd('LspAttach', {
    group = group,
    callback = function(event)
      local bufnr = event.buf
      local client = vim.lsp.get_client_by_id(event.data.client_id)
      if not client then
        return
      end

      local function map(keys, func, desc, mode)
        vim.keymap.set(mode or 'n', keys, func, { buffer = bufnr, desc = 'LSP: ' .. desc })
      end

      local telescope = require 'telescope.builtin'
      map('<leader>lr', vim.lsp.buf.rename, '[R]e[n]ame')
      map('<leader>la', vim.lsp.buf.code_action, '[G]oto Code [A]ction', { 'n', 'x' })
      map('gr', telescope.lsp_references, '[G]oto [R]eferences')
      map('gI', telescope.lsp_implementations, '[G]oto [I]mplementation')
      map('gd', function()
        require('custom.adinsure').goto_definition { fallback = telescope.lsp_definitions }
      end, '[G]oto [D]efinition')
      map('gD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')
      map('<leader>ls', telescope.lsp_document_symbols, 'Open Document Symbols')
      map('<leader>sW', telescope.lsp_dynamic_workspace_symbols, 'Open Workspace Symbols')
      map('gs', telescope.lsp_type_definitions, '[G]oto [T]ype Definition')

      if client:supports_method(methods.textDocument_inlayHint, bufnr) then
        settings.apply_inlay_hints(settings.get('inlay_hints', false), bufnr)
        map('<leader>th', function()
          local state = not settings.get('inlay_hints', false)
          settings.set('inlay_hints', state)
          settings.apply_inlay_hints(state)
        end, '[T]oggle Inlay [H]ints')
      end

      if client:supports_method(methods.textDocument_documentHighlight, bufnr) and #vim.api.nvim_get_autocmds { group = highlights, buffer = bufnr } == 0 then
        vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
          group = highlights,
          buffer = bufnr,
          callback = vim.lsp.buf.document_highlight,
        })
        vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
          group = highlights,
          buffer = bufnr,
          callback = vim.lsp.buf.clear_references,
        })
      end
    end,
  })

  vim.api.nvim_create_autocmd('LspDetach', {
    group = group,
    callback = function(event)
      for _, client in ipairs(vim.lsp.get_clients { bufnr = event.buf, method = methods.textDocument_documentHighlight }) do
        if client.id ~= event.data.client_id then
          return
        end
      end
      vim.api.nvim_clear_autocmds { group = highlights, buffer = event.buf }
      if vim.api.nvim_buf_is_loaded(event.buf) then
        vim.api.nvim_buf_call(event.buf, vim.lsp.buf.clear_references)
      end
    end,
  })
end

-- LSP domain: global restart; buffer-local keymaps live on LspAttach.
vim.keymap.set('n', '<leader>lR', '<cmd>lsp restart<CR>', { desc = 'Restart LSP', silent = true })

return {
  {
    'folke/lazydev.nvim',
    ft = 'lua',
    opts = {
      library = {
        { path = '${3rd}/luv/library', words = { 'vim%.uv' } },
      },
    },
  },
  {
    'neovim/nvim-lspconfig',
    dependencies = {
      { 'mason-org/mason.nvim', opts = {} },
      'mason-org/mason-lspconfig.nvim',
      'WhoIsSethDaniel/mason-tool-installer.nvim',
      { 'j-hui/fidget.nvim', opts = {} },
      'saghen/blink.cmp',
      'b0o/schemastore.nvim',
    },
    config = function()
      setup_buffer_behavior()

      -- Mason skips the Roslyn package and roslyn_ls fails checkhealth when
      -- dotnet is missing from PATH; the SDK may live in ~/.dotnet instead.
      require('custom.core.env').ensure_dotnet(vim.fs.normalize '~/.dotnet')

      local severity = vim.diagnostic.severity
      vim.diagnostic.config {
        severity_sort = true,
        update_in_insert = false,
        float = { border = 'rounded', source = 'if_many' },
        underline = { severity = severity.ERROR },
        signs = vim.g.have_nerd_font and {
          text = {
            [severity.ERROR] = '󰅚 ',
            [severity.WARN] = '󰀪 ',
            [severity.INFO] = '󰋽 ',
            [severity.HINT] = '󰌶 ',
          },
        } or {},
        virtual_text = { source = 'if_many', spacing = 2 },
        virtual_lines = false,
        jump = {
          on_jump = function(diagnostic, bufnr)
            if diagnostic then
              vim.diagnostic.open_float { bufnr = bufnr, scope = 'cursor', focus = false }
            end
          end,
        },
      }

      local servers = {
        'angularls',
        'astro',
        'cssls',
        'emmet_language_server',
        'eslint',
        'html',
        'jsonls',
        'lua_ls',
        'rust_analyzer',
        'vtsls',
      }

      -- rust-analyzer comes from rustup (component) so it updates with the
      -- toolchain; a Mason copy would shadow it on PATH.
      local mason_servers = vim.tbl_filter(function(name)
        return name ~= 'rust_analyzer'
      end, servers)

      -- Mason supplies executables and package name mappings. This list owns
      -- activation, including when servers are installed outside Mason.
      require('mason-lspconfig').setup { automatic_enable = false }
      require('mason-tool-installer').setup {
        ensure_installed = vim.list_extend(
          mason_servers,
          vim.list_extend(tools.names(), {
            {
              'roslyn-language-server',
              condition = function()
                return vim.fn.executable 'dotnet' == 1
              end,
            },
          })
        ),
      }

      vim.lsp.config('*', { capabilities = require('blink.cmp').get_lsp_capabilities() })
      -- JDTLS is started by ftplugin/java.lua with a workspace per project.
      vim.lsp.enable(vim.list_extend(servers, { 'roslyn_ls' }))
    end,
  },
}
