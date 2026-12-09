local cmd = vim.fn.executable("postgres-language-server") == 1 and "postgres-language-server" or "postgrestools"

return {
  cmd = { cmd, "lsp-proxy" },
}
