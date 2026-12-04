require "nvchad.autocmds"
require "render-markdown-highlights"

-- Recompile base46 at every startup so nvim picks up the latest wallbash palette,
-- and bust the theme module cache whenever base46 recompiles (theme/wallpaper switch).
vim.api.nvim_create_autocmd("User", {
  pattern = "VeryLazy",
  once = true,
  callback = function()
    local reload = require "plenary.reload"
    local reload_module = reload.reload_module

    reload.reload_module = function(name, ...)
      reload_module(name, ...)

      if name == "base46" then
        reload_module("themes.wallbash", true)
      end
    end

    require("base46").load_all_highlights()
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  callback = function(args)
    pcall(vim.treesitter.start, args.buf)
  end,
})

-- El tema base46 pinta los números de línea en un gris casi negro (#42464e),
-- que no se distingue del fondo. Los pasamos al gris claro del tema para que
-- se lean igual que el resto de los símbolos de la UI (tree, separadores, etc).
local function line_number_hl()
  local ok, colors = pcall(function()
    return require("base46").get_theme_tb "base_30"
  end)

  local fg = ok and colors.light_grey or "#6f737b"
  local cursor_fg = ok and colors.white or "#abb2bf"

  vim.api.nvim_set_hl(0, "LineNr", { fg = fg })
  vim.api.nvim_set_hl(0, "LineNrAbove", { fg = fg })
  vim.api.nvim_set_hl(0, "LineNrBelow", { fg = fg })
  vim.api.nvim_set_hl(0, "CursorLineNr", { fg = cursor_fg })
end

line_number_hl()
vim.api.nvim_create_autocmd("User", { pattern = "NvThemeReload", callback = line_number_hl })
vim.api.nvim_create_autocmd("ColorScheme", { callback = line_number_hl })

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client and (client.name == "hls" or client.name == "jdtls") then
      client.server_capabilities.semanticTokensProvider = nil
    end
  end,
})

local function fix_lsp_hl()
  local links = {
    ["@lsp.type.class"] = "@type",
    ["@lsp.type.interface"] = "@type",
    ["@lsp.type.enum"] = "@type",
    ["@lsp.type.record"] = "@type",
    ["@lsp.type.typeParameter"] = "@type",
    ["@lsp.type.method"] = "@function.method",
    ["@lsp.type.function"] = "@function",
    ["@lsp.type.parameter"] = "@variable.parameter",
    ["@lsp.type.variable"] = "@variable",
    ["@lsp.type.property"] = "@property",
    ["@lsp.type.enumMember"] = "@constant",
    ["@lsp.type.modifier"] = "@keyword",
    ["@lsp.type.keyword"] = "@keyword",
    ["@lsp.type.annotation"] = "@attribute",
    ["@lsp.type.namespace"] = "@module",
    ["@lsp.type.string"] = "@string",
    ["@lsp.type.number"] = "@number",
    ["@lsp.type.operator"] = "@operator",
    ["@lsp.type.comment"] = "@comment",
  }
  for from, to in pairs(links) do
    vim.api.nvim_set_hl(0, from, { link = to })
  end
end

fix_lsp_hl()
vim.api.nvim_create_autocmd("ColorScheme", { callback = fix_lsp_hl })

local function haskell_hl()
  local pink = "#f0457f"
  local green = "#a9d42c"
  local purple = "#a066e8"
  local cyan = "#5fd0e0"
  local gray = "#8a8a8a"

  local groups = {
    ["@keyword"] = { fg = pink },
    ["@keyword.import"] = { fg = pink },
    ["@keyword.directive"] = { fg = pink },
    ["@keyword.conditional"] = { fg = pink },
    ["@operator"] = { fg = pink },
    ["@punctuation.delimiter"] = { fg = pink },
    ["@type"] = { fg = purple },
    ["@constructor"] = { fg = purple },
    ["@number"] = { fg = purple },
    ["@function"] = { fg = green },
    ["@variable.member"] = { fg = "#e6e6e6" },
    ["@module"] = { fg = purple },
    ["@comment"] = { fg = gray },
  }
  for name, spec in pairs(groups) do
    vim.api.nvim_set_hl(0, name .. ".haskell", spec)
  end
end

haskell_hl()
vim.api.nvim_create_autocmd("ColorScheme", { callback = haskell_hl })
