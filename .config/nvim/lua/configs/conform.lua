return {
  formatters_by_ft = {
    lua = { "stylua" },
    css = { "prettier" },
    html = { "prettier" },
    htmldjango = { "prettier" },
    haskell = { "fourmolu" },
    c = { "clang-format" },
    cpp = { "clang-format" },
    java = { "google-java-format" },
    kotlin = { "ktlint" },
    python = { "ruff_fix", "ruff_format", "ruff_organize_imports" },
  },
  format_on_save = {
    timeout_ms = 500,
    lsp_fallback = false,
  },
}
