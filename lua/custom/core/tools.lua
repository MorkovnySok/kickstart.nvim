-- Single source of the external formatter tool list: adding a tool or a
-- filetype happens once here — lsp.lua installs it via Mason,
-- formatting.lua maps it onto filetypes via conform.
local M = {}

M.formatters = {
  { tool = 'stylua', filetypes = { 'lua' } },
  {
    tool = 'prettier',
    filetypes = {
      'astro',
      'css',
      'graphql',
      'handlebars',
      'html',
      'htmlangular',
      'javascript',
      'javascriptreact',
      'json',
      'jsonc',
      'less',
      'markdown',
      'scss',
      'typescript',
      'typescriptreact',
      'yaml',
    },
  },
}

--- Plain package names for mason-tool-installer.
function M.names()
  local names = {}
  for _, tool in ipairs(M.formatters) do
    names[#names + 1] = tool.tool
  end
  return names
end

--- filetype -> conform formatter list for formatters_by_ft.
function M.formatters_by_ft()
  local by_ft = {}
  for _, tool in ipairs(M.formatters) do
    for _, filetype in ipairs(tool.filetypes) do
      by_ft[filetype] = { tool.tool }
    end
  end
  return by_ft
end

return M
