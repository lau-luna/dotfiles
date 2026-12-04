return {
    "3rd/image.nvim",
    opts = {
        backend = "kitty",
        integrations = {
            markdown = {
                enabled = true,
                clear_in_insert_mode = false,
                download_remote_images = true,
                only_render_image_at_cursor = false,
                filetypes = { "markdown", "vimwiki" },
            },
        },
        max_width = 100,
        max_height = 20,
        max_height_window_percentage = math.huge,
        max_width_window_percentage = math.huge,
        window_overlap_clear_enabled = true,
    },

    init = function()
        vim.api.nvim_create_autocmd("BufReadCmd", {
            pattern = { "*.png", "*.jpg", "*.jpeg", "*.gif", "*.webp" },
            callback = function(args)
                local filepath = args.match

                -- 1. Prepara el buffer limpio sin texto binario
                vim.cmd "enew"
                local buf = vim.api.nvim_get_current_buf()
                vim.api.nvim_buf_set_name(buf, filepath)
                vim.bo[buf].buftype = "nofile"
                vim.bo[buf].bufhidden = "hide"
                vim.bo[buf].swapfile = false

                -- 2. Programa el dibujado de la imagen usando la API del plugin
                vim.schedule(function()
                    local ok, image_api = pcall(require, "image")
                    if ok then
                        local img = image_api.from_file(filepath, {
                            window = vim.api.nvim_get_current_win(),
                            buffer = buf,
                        })
                        if img ~= nil then
                            img:render()
                        end
                    end
                end)
            end,
        })
    end,

    config = function(_, opts)
        require("image").setup(opts)
    end,
}
