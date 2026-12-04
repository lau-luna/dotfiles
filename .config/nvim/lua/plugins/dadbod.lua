return {
    {
        "tpope/vim-dadbod",
        cmd = { "DB" },
    },

    {
        "kristijanhusak/vim-dadbod-completion",
        dependencies = {
            "tpope/vim-dadbod",
            "kristijanhusak/vim-dadbod-ui",
        },
        ft = { "sql", "mysql", "plsql" },

        init = function()
            vim.api.nvim_create_autocmd("FileType", {
                pattern = { "sql", "mysql", "plsql" },
                callback = function()
                    require("cmp").setup.buffer {
                        sources = {
                            { name = "vim-dadbod-completion" },
                            { name = "buffer" },
                        },
                    }
                end,
            })
        end,
    },

    {
        "kristijanhusak/vim-dadbod-ui",

        dependencies = {
            "tpope/vim-dadbod",
        },

        cmd = {
            "DBUI",
            "DBUIToggle",
            "DBUIAddConnection",
            "DBUIFindBuffer",
        },

        keys = {
            {
                "<leader>db",
                "<cmd>DBUIToggle<CR>",
                desc = "DB UI: toggle",
            },

            {
                "<leader>dA",
                "<cmd>DBUIAddConnection<CR>",
                desc = "DB UI: agregar conexion",
            },
        },

        init = function()
            vim.g.db_ui_win_position = "right"

            vim.g.db_ui_use_nerd_fonts = 1

            vim.g.db_ui_auto_execute_table_helpers = 1

            vim.g.db_ui_execute_on_save = 1

            vim.g.db_ui_save_location = vim.fn.expand "~/sql"
            vim.g.db_ui_tmp_query_location = vim.fn.expand "~/sql/tmp"

            vim.g.dbs = {
                {
                    name = "facu",
                    url = "postgres://postgres@127.0.0.1:5432/facu",
                },

                {
                    name = "kromia",
                    url = "postgres://postgres@127.0.0.1:5432/kromia",
                },

                {
                    name = "lau",
                    url = "postgres://postgres@127.0.0.1:5432/lau",
                },

                {
                    name = "postgres",
                    url = "postgres://postgres@127.0.0.1:5432/postgres",
                },
            }
        end,

        config = function()
           -- Ejecutar la query bajo el cursor usando el search_path del archivo
vim.keymap.set("n", "<leader>dr", function()
  local buf = vim.api.nvim_get_current_buf()

  local url = vim.b[buf].db
  if not url or url == "" then
    vim.notify("Buffer sin conexión: corré :DBUIFindBuffer", vim.log.levels.WARN)
    return
  end

  local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)

  -- primer "set search_path" del archivo
  local setline
  for _, l in ipairs(lines) do
    if l:lower():match "^%s*set%s+search_path" then
      setline = l
      break
    end
  end

  -- sentencia bajo el cursor: de ; a ;
  local row = vim.api.nvim_win_get_cursor(0)[1]
  local s, e = row, row
  while s > 1 and not lines[s - 1]:match ";%s*$" do
    s = s - 1
  end
  while e < #lines and not lines[e]:match ";%s*$" do
    e = e + 1
  end

  local stmt = table.concat(vim.list_slice(lines, s, e), "\n")
  local sql = (setline and (setline .. "\n") or "") .. stmt

  local tmp = vim.fn.tempname() .. ".sql"
  vim.fn.writefile(vim.split(sql, "\n"), tmp)
  vim.cmd("DB " .. url .. " < " .. vim.fn.fnameescape(tmp))
end, { desc = "Ejecutar query bajo el cursor con search_path" })
            -- ═══════════════════════════════════════════════
            -- SQL: ejecutar con Ctrl + E
            -- ═══════════════════════════════════════════════

            vim.api.nvim_create_autocmd("FileType", {
                pattern = { "sql", "mysql", "plsql" },

                callback = function(opts)
                    -- Normal mode:
                    -- Ejecuta todo el archivo
                    vim.keymap.set("n", "<C-e>", "<cmd>DB<CR>", {
                        buffer = opts.buf,
                        desc = "Ejecutar todo",
                    })

                    -- Visual mode:
                    -- Ejecuta solamente la selección
                    vim.keymap.set("v", "<C-e>", ":DB<CR>", {
                        buffer = opts.buf,
                        desc = "Ejecutar seleccion",
                    })
                end,
            })

            -- ═══════════════════════════════════════════════
            -- DBOUT
            -- Salida de PostgreSQL con colores One Dark
            -- ═══════════════════════════════════════════════

            vim.api.nvim_create_autocmd("FileType", {
                pattern = "dbout",

                callback = function()
                    vim.wo.wrap = false

                    -- ───────────────────────────────────────────
                    -- One Dark palette
                    -- ───────────────────────────────────────────

                    vim.api.nvim_set_hl(0, "DboutText", {
                        fg = "#98C379",
                    })

                    vim.api.nvim_set_hl(0, "DboutHeader", {
                        fg = "#61AFEF",
                        bold = true,
                    })

                    vim.api.nvim_set_hl(0, "DboutBorder", {
                        fg = "#5C6370",
                    })

                    vim.api.nvim_set_hl(0, "DboutNull", {
                        fg = "#E06C75",
                        italic = true,
                    })

                    vim.api.nvim_set_hl(0, "DboutNumber", {
                        fg = "#D19A66",
                    })

                    -- ───────────────────────────────────────────
                    -- Syntax
                    -- ───────────────────────────────────────────

                    vim.cmd [[
            syntax clear

            " ────────────────────────────────────────
            " Texto / strings
            " ────────────────────────────────────────

            syntax match DboutText /[a-zA-Z_]\w*/
            highlight default link DboutText DboutText


            " ────────────────────────────────────────
            " Cabecera
            " ────────────────────────────────────────

            syntax match DboutHeaderLine /^│.*\ze\n├/ contains=DboutHeaderWord,DboutBorder

            syntax match DboutHeaderWord /[a-zA-Z_]\w*/ contained

            highlight default link DboutHeaderWord DboutHeader


            " ────────────────────────────────────────
            " Bordes de la tabla
            " ────────────────────────────────────────

            syntax match DboutBorder /[┌┬┐├┼┤└┴┘│─]/ containedin=ALL

            highlight default link DboutBorder DboutBorder


            " ────────────────────────────────────────
            " NULL
            " ────────────────────────────────────────

            syntax keyword DboutNull NULL containedin=ALL

            highlight default link DboutNull DboutNull


            " ────────────────────────────────────────
            " Números
            " ────────────────────────────────────────

            syntax match DboutNumber /\<\d\+\(\.\d\+\)\?\>/ containedin=ALL

            highlight default link DboutNumber DboutNumber
          ]]
                end,
            })
        end,
    },
}
