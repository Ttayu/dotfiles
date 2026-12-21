return {
  -- 診断 (とそのコードアクション) だけ使う。ほかの機能は ty が出す
  on_init = function(client)
    for name in pairs(client.server_capabilities) do
      if name:match("Provider$") and name ~= "codeActionProvider" then
        client.server_capabilities[name] = false
      end
    end
  end,
  settings = {
    basedpyright = {
      -- disableLanguageServices = true,
      -- disableOrganizeImports = true,
      analysis = {
        typeCheckingMode = 'basic',
      }
    }
  }
}
