return {
  {
    "glacambre/firenvim",
    lazy = false,
    build = ":call firenvim#install(0)",
    config = function()
      vim.g.firenvim_config = {
        globalSettings = {
          cmdlineTimeout = 3000,
        },
        localSettings = {
          [".*"] = {
            takeover = "always",
            cmdline = "neovim",
          },
        },
      }

      local function firenvim_setup()
        vim.o.laststatus = 0
        vim.o.showtabline = 0
        vim.opt_local.number = true
        vim.opt_local.relativenumber = false
        vim.opt_local.signcolumn = "yes"
        vim.opt_local.wrap = true
        vim.opt_local.linebreak = true

        vim.schedule(function()
          -- Forzar carga de plugins necesarios con lazy.nvim
          pcall(function()
            require("lazy").load({
              plugins = { "nvim-lspconfig", "nvim-treesitter" },
            })
          end)

          -- Re-ejecutar configs explícitamente (por si no corrieron con lazy.load)
          vim.schedule(function()
            pcall(require, "configs.lspconfig")
            -- Forzar inicio de Treesitter en el buffer actual
            local bufnr = vim.api.nvim_get_current_buf()
            if bufnr then
              pcall(vim.treesitter.start, bufnr)
            else
              pcall(vim.treesitter.start)
            end
          end)
        end)
      end

      if vim.g.started_by_firenvim == true then
        firenvim_setup()
      end

      vim.api.nvim_create_autocmd({ "UIEnter", "BufEnter", "FileType" }, {
        callback = function()
          local is_firenvim = vim.g.started_by_firenvim == true
          if not is_firenvim then
            local ok, chan_info = pcall(vim.api.nvim_get_chan_info, vim.v.event.chan)
            if ok and chan_info and chan_info.client then
              if chan_info.client.name == "Firenvim" then
                is_firenvim = true
              end
            end
          end
          if is_firenvim then
            firenvim_setup()
          end
        end,
      })

      -- Re-attach LSPs if servers become available later
      vim.api.nvim_create_autocmd({ "BufEnter", "FileType", "InsertLeave", "TextChanged", "TextChangedI" }, {
        group = vim.api.nvim_create_augroup("FirenvimLsp", { clear = true }),
        callback = function()
          if vim.g.started_by_firenvim == true then
            pcall(function()
              require("lazy").load({ plugins = { "nvim-lspconfig", "nvim-treesitter" } })
            end)
            vim.schedule(function()
              pcall(require, "configs.lspconfig")
              local bufnr = vim.api.nvim_get_current_buf()
              if bufnr then
                pcall(vim.treesitter.start, bufnr)
              else
                pcall(vim.treesitter.start)
              end
            end)
          end
        end,
      })
    end,
  },
}
