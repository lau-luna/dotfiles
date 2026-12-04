return {
  "nvim-neotest/neotest",
  dependencies = {
    "nvim-neotest/nvim-nio",
    "nvim-lua/plenary.nvim",
    "antoinemadec/FixCursorHold.nvim",
    "nvim-treesitter/nvim-treesitter",
    "nvim-neotest/neotest-python",
    "rcasia/neotest-java",
  },
  config = function()
    require("neotest").setup({
      adapters = {
        require("neotest-python")({
          runner = "pytest",
        }),
        require("neotest-java")({
          -- neotest-java detecta automáticamente Maven (pom.xml) o
          -- Gradle (build.gradle / build.gradle.kts), incluidos multimódulo.
          incremental_build = true,
        }),
      },
    })
  end,
}
