local servers = {
  rust = { cmd = { "rust-analyzer" }, filetypes = { "rust" }, markers = { "Cargo.toml" } },
  lua = { cmd = { "lua-language-server" }, filetypes = { "lua" }, markers = { ".luarc.json", ".git" } },
  qml = { cmd = { "qmlls6" }, filetypes = { "qml", "qmljs" }, markers = { "shell.qml", ".qmlls.ini", ".git" } },
  ts = { cmd = { "typescript-language-server", "--stdio" }, filetypes = { "javascript", "typescript" }, markers = { "package.json", ".git" } },
  css = { cmd = { "vscode-css-language-server", "--stdio" }, filetypes = { "css" }, markers = { ".git" } },
  glsl = { cmd = { "glsl_analyzer" }, filetypes = { "glsl", "frag", "vert" }, markers = { ".git" } },
}

for name, server in pairs(servers) do
  if vim.fn.executable(server.cmd[1]) == 1 then
    vim.lsp.config(name, {
      cmd = server.cmd,
      filetypes = server.filetypes,
      root_markers = server.markers,
    })
    vim.lsp.enable(name)
  end
end

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(event)
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if client and client:supports_method("textDocument/completion") then
      vim.lsp.completion.enable(true, client.id, event.buf, { autotrigger = true })
    end
    local map = function(keys, fn)
      vim.keymap.set("n", keys, fn, { buffer = event.buf })
    end
    map("gd", vim.lsp.buf.definition)
    map("K", vim.lsp.buf.hover)
    map("<leader>r", vim.lsp.buf.rename)
    map("<leader>a", vim.lsp.buf.code_action)
    map("<leader>l", function()
      vim.lsp.buf.format({ async = true })
    end)
  end,
})

vim.diagnostic.config({
  virtual_text = { spacing = 2, prefix = "●" },
  severity_sort = true,
  float = { border = "rounded" },
})
