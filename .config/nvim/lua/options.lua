require "nvchad.options"

-- add yours here!

-- local o = vim.o
-- o.cursorlineopt ='both' -- to enable cursorline!
vim.opt.spelllang = { "en", "es" }

vim.g.python3_host_prog = "/usr/bin/python3"
vim.o.conceallevel = 2
vim.opt.concealcursor = "nc"

vim.opt.number = true
vim.opt.relativenumber = true

vim.filetype.add({
    extension = { jinja = "jinja", jinja2 = "jinja", j2 = "jinja" },
    filename = {
        ["docker-compose.yml"] = "yaml.docker-compose",
        ["docker-compose.yaml"] = "yaml.docker-compose",
        ["compose.yml"] = "yaml.docker-compose",
        ["compose.yaml"] = "yaml.docker-compose",
    },
})
