require "nvchad.mappings"

local map = vim.keymap.set

-- ============= GENERAL =============
map("n", ";", ":", { desc = "CMD enter command mode" })
map("i", "jk", "<ESC>")

-- ============= BUFFER MANAGEMENT =============
map("n", "<leader>e", "<cmd>NvimTreeToggle<cr>", { desc = "Toggle NvimTree" })
map("n", "<leader>x", "<cmd>bd<CR>", { desc = "Cerrar buffer" })
map("n", "<leader>X", "<cmd>bd!<CR>", { desc = "Cerrar buffer (forzado)" })

-- ============= WINDOW / TMUX NAVIGATION =============
-- vim-tmux-navigator: cambia de ventana en Neovim y, si está en el borde,
-- pasa el foco al panel de tmux correspondiente.
map("n", "<C-h>", "<cmd>TmuxNavigateLeft<cr>", { desc = "Mover a la izquierda" })
map("n", "<C-l>", "<cmd>TmuxNavigateRight<cr>", { desc = "Mover a la derecha" })
map("n", "<C-j>", "<cmd>TmuxNavigateDown<cr>", { desc = "Mover abajo" })
map("n", "<C-k>", "<cmd>TmuxNavigateUp<cr>", { desc = "Mover arriba" })

-- ============= WINDOW RESIZE =============
map("n", "<C-S-Down>", "<cmd>resize -2<CR>", { desc = "Reducir altura" })
map("n", "<C-S-Up>", "<cmd>resize +2<CR>", { desc = "Aumentar altura" })
map("n", "<C-S-Left>", "<cmd>vertical resize -2<CR>", { desc = "Reducir ancho" })
map("n", "<C-S-Right>", "<cmd>vertical resize +2<CR>", { desc = "Aumentar ancho" })

-- ============= LSP & FORMAT =============
map("n", "<F12>", function()
    vim.lsp.buf.format { async = true }
end, { desc = "Formatear archivo" })
map("n", "<leader>fL", "<cmd>LspStop<cr><cmd>LspStart<cr>", { desc = "Reiniciar LSP" })

-- ============= UTILITIES =============
map("n", "<leader>rn", function()
    vim.wo.relativenumber = not vim.wo.relativenumber
end, { desc = "Toggle relative number" })
map("n", "<leader>jv", function()
    local file = vim.fn.expand "%:p"
    vim.cmd("botright 15split | terminal openjml -esc " .. file)
end, { desc = "OpenJML: verificar archivo" })

-- ============= LATEX =============
map("n", "<leader>lc", "<cmd>VimtexCompile<cr>", { desc = "Compilar LaTeX" })
map("n", "<leader>lC", "<cmd>VimtexCompileContinuous<cr>", { desc = "Compilación continua LaTeX" })
map("n", "<leader>lv", "<cmd>VimtexView<cr>", { desc = "Ver PDF en Zathura" })
map("n", "<leader>lt", "<cmd>VimtexStop<cr>", { desc = "Detener compilación" })
map("n", "<leader>le", "<cmd>VimtexErrors<cr>", { desc = "Mostrar errores de LaTeX" })
map("n", "<leader>lx", "<cmd>VimtexClean<cr>", { desc = "Limpiar archivos auxiliares" })

-- ============= MARKDOWN =============
map("n", "<leader>md", ":RenderMarkdown toggle<CR>", { desc = "Toggle Markdown Render" })
map("n", "<leader>mp", "<cmd>MarkdownPreviewToggle<CR>", { desc = "Markdown Preview Toggle" })
map("n", "<leader>mt", function()
    vim.cmd "w"
    vim.cmd "!txc -f % | glow"
end, { desc = "Markdown to terminal" })

map("n", "<leader>md", ":RenderMarkdown toggle<CR>", { desc = "Toggle Markdown Render" })

map("n", "<leader>mt", function()
    vim.cmd "w"
    vim.cmd "!txc -f % | glow"
end)

map("n", "<leader>mp", "<cmd>MarkdownPreviewToggle<CR>", {
    desc = "Markdown Preview",
})

-- PlantUML preview en vivo (plantuml.nvim)
map("n", "<leader>ps", "<cmd>PlantumlServerStart<CR>", { desc = "Iniciar servidor PlantUML" })
map("n", "<leader>pp", "<cmd>PlantumlLaunchBrowser<CR>", { desc = "Abrir preview PlantUML" })
map("n", "<leader>pS", "<cmd>PlantumlServerStop<CR>", { desc = "Detener servidor PlantUML" })
map("n", "<leader>pr", "<cmd>PlantumlUpdate<CR>", { desc = "Refrescar preview PlantUML" })
map("n", "<leader>pc", "<cmd>make<CR>", { desc = "Compilar PlantUML a imagen" })

-- Deactivate arrow keys
map("n", "<Up>", "<Nop>")
map("n", "<Down>", "<Nop>")
map("n", "<Left>", "<Nop>")
map("n", "<Right>", "<Nop>")
