return {
  on_init = function(client)
    local provider = client.server_capabilities.semanticTokensProvider
    if not provider or not provider.legend then
      return
    end
    -- OmniSharp can send token names with spaces, which are invalid in
    -- Neovim highlight group names.
    for _, tokens in ipairs { provider.legend.tokenModifiers or {}, provider.legend.tokenTypes or {} } do
      for i, token in ipairs(tokens) do
        tokens[i] = token:gsub(' ', '_')
      end
    end
  end,
}
