return {
  "mfussenegger/nvim-dap-python",
  ft = "python",
  dependencies = { "mfussenegger/nvim-dap" },
  config = function()
    local debugpy_python = vim.fn.stdpath("data") .. "/mason/packages/debugpy/venv/bin/python"
    require("dap-python").setup(debugpy_python)

    local map = vim.keymap.set
    map("n", "<leader>dpr", function() require("dap-python").test_method() end, { desc = "DAP: Debug test method" })
    map("n", "<leader>dpc", function() require("dap-python").test_class() end, { desc = "DAP: Debug test class" })
  end,
}
