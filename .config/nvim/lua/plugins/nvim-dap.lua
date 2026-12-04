return {
  "mfussenegger/nvim-dap",
  config = function()
    local map = vim.keymap.set
    local dap = require("dap")
    local mason_path = vim.fn.stdpath("data") .. "/mason/packages/netcoredbg/netcoredbg"
    local netcoredbg_adapter = {
      type = "executable",
      command = mason_path,
      args = { "--interpreter=vscode" },
    }
    dap.adapters.netcoredbg = netcoredbg_adapter
    dap.adapters.coreclr = netcoredbg_adapter
    dap.configurations.cs = {
      {
        type = "coreclr",
        name = "LAUNCH directly from nvim",
        request = "launch",
        program = function()
          return require("dap-dll-autopicker").build_dll_path()
        end
      },
    }
    -- Resuelve la main class a partir del layout Maven/Gradle
    -- (src/main/java/com/ejemplo/Main.java -> com.ejemplo.Main).
    local function current_main_class()
      local file = vim.api.nvim_buf_get_name(0)
      local package = file:match("[/\\]src[/\\]main[/\\]java[/\\](.+)%.java$")
      if package then
        return package:gsub("[/\\]", ".")
      end
      return vim.fn.input("Main class (e.g. com.example.Main): ", "")
    end

    dap.configurations.java = {
      {
        type = "java",
        request = "launch",
        name = "Debug (Launch) - Current main class (Maven/Gradle)",
        mainClass = current_main_class,
      },
      {
        type = "java",
        request = "attach",
        name = "Debug (Attach) - Maven surefire / Gradle --debug-jvm (5005)",
        hostName = "127.0.0.1",
        port = 5005,
      },
      {
        type = "java",
        request = "attach",
        name = "Debug (Attach) - Remote",
        hostName = "127.0.0.1",
        port = 5005,
      },
    }
    map("n", "<F7>", dap.step_out, { desc = "DAP: Step out" })
    map("n", "<F8>", dap.step_into, { desc = "DAP: Step into" })
    map("n", "<F9>", dap.step_over, { desc = "DAP: Step over" })
    map("n", "<F10>", dap.continue, { desc = "DAP: Continue/Start" })
    map("n", "<F11>", dap.toggle_breakpoint, { desc = "DAP: Toggle breakpoint" })
    map("n", "<F12>", dap.run_last, { desc = "DAP: Run last" })
    map("n", "<leader>dr", dap.repl.open, { desc = "DAP: REPL open" })
  end,
}
