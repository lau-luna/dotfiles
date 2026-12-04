local jdtls = require "jdtls"

-- DAP bundles
local bundles = {
  vim.fn.glob(
    vim.fn.stdpath "data" .. "/mason/packages/java-debug-adapter/extension/server/com.microsoft.java.debug.plugin-*.jar",
    true
  ),
}
vim.list_extend(
  bundles,
  vim.split(vim.fn.glob(vim.fn.stdpath "data" .. "/mason/packages/java-test/extension/server/*.jar", true), "\n")
)

-- ============ DAP: depuración de tests Java (Maven y Gradle) ============

local DEBUG_PORT = 5005

---Raíz del proyecto Java para el archivo actual (misma detección que start_jdtls).
local function project_root(file)
  if not file or file == "" then
    return nil
  end
  return jdtls.setup.find_root({
    "mvnw",
    "gradlew",
    "pom.xml",
    "build.gradle",
    "build.gradle.kts",
    "settings.gradle",
  }, file)
end

---Detecta el build tool del proyecto y devuelve su ejecutable.
local function build_tool(root)
  local function has(name)
    return vim.uv.fs_stat(root .. "/" .. name) ~= nil
  end

  if has "pom.xml" then
    return "maven", has "mvnw" and (root .. "/mvnw") or "mvn"
  end

  if has "build.gradle" or has "build.gradle.kts" or has "settings.gradle" or has "gradlew" then
    return "gradle", has "gradlew" and (root .. "/gradlew") or "gradle"
  end
end

---Nombre del método de test bajo el cursor, si lo hay.
local function method_under_cursor(bufnr)
  local ok, node = pcall(vim.treesitter.get_node, { bufnr = bufnr })
  if not ok or not node then
    return nil
  end

  while node do
    local kind = node:type()
    if kind == "method_declaration" or kind == "constructor_declaration" then
      local name = node:field("name")[1]
      if name then
        return vim.treesitter.get_node_text(name, bufnr)
      end
      return nil
    end
    node = node:parent()
  end
end

---Comando para lanzar en modo debug el test bajo el cursor.
local function debug_test_command(tool, bin, bufnr)
  local class = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(bufnr), ":t:r")
  local method = method_under_cursor(bufnr)

  if tool == "maven" then
    -- Surefire escucha en el puerto 5005 y suspende hasta que nos conectemos.
    local selector = class .. (method and ("#" .. method) or "")
    return {
      bin,
      "-B",
      "-Dmaven.surefire.debug",
      "-Dtest=" .. selector,
      "-DfailIfNoTests=false",
      "test",
    }
  end

  -- Gradle: --tests usa notación Clase.método (con wildcard para el paquete).
  local selector = "*." .. class .. (method and ("." .. method) or "")
  return { bin, "test", "--tests", selector, "--debug-jvm", "--rerun-tasks" }
end

local function read_log(path)
  local ok, lines = pcall(vim.fn.readfile, path)
  return ok and lines or {}
end

---Espera a que el proceso abra el puerto de debug y se attacha con nvim-dap.
local function attach_when_ready(tool, log_file)
  local attempts, max_attempts = 0, 30

  local function try_attach()
    attempts = attempts + 1

    if attempts > max_attempts then
      local log = read_log(log_file)
      if #log > 0 then
        vim.notify("Timeout: " .. tool .. " no levantó. Salida:\n" .. table.concat(log, "\n"), vim.log.levels.ERROR)
      else
        vim.notify(
          "Timeout: " .. tool .. " tardó más de " .. (max_attempts * 2) .. "s. ¿Compilando?",
          vim.log.levels.ERROR
        )
      end
      return
    end

    local port_open = vim.fn.system("ss -tlnp | grep -q " .. DEBUG_PORT .. " && echo yes || echo no")
    if port_open:match "yes" then
      vim.schedule(function()
        vim.notify("Connected debugger! Time to hunt down bugs! ( -_•)▄︻デ══━一", vim.log.levels.INFO)
        require("dap").run {
          type = "java",
          request = "attach",
          name = "Auto attach (" .. tool .. ")",
          hostName = "127.0.0.1",
          port = DEBUG_PORT,
        }
      end)
      return
    end

    if attempts % 5 == 0 then
      vim.notify(
        "Esperando a " .. tool .. " (intento " .. attempts .. "/" .. max_attempts .. ")...",
        vim.log.levels.INFO
      )
    end
    vim.defer_fn(try_attach, 2000)
  end

  vim.defer_fn(try_attach, 3000)
end

---Depura el test bajo el cursor usando Maven o Gradle según el proyecto.
local function debug_java_test(bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()

  local root = project_root(vim.api.nvim_buf_get_name(bufnr))
  if not root then
    vim.notify("No encontré pom.xml ni build.gradle para depurar el test", vim.log.levels.WARN)
    return
  end

  local tool, bin = build_tool(root)
  if not tool then
    vim.notify("No pude detectar Maven ni Gradle en " .. root, vim.log.levels.WARN)
    return
  end

  if vim.fn.executable "ss" == 0 then
    vim.notify("'ss' no está instalado. Instalalo con: sudo apt install iproute2", vim.log.levels.ERROR)
    return
  end

  local log_file = "/tmp/java-debug-" .. tool .. ".log"
  vim.fn.delete(log_file)

  local cmd = debug_test_command(tool, bin, bufnr)
  local shell_cmd = table.concat(vim.tbl_map(vim.fn.shellescape, cmd), " ")
    .. " >"
    .. vim.fn.shellescape(log_file)
    .. " 2>&1"

  vim.fn.jobstart({ "bash", "-c", shell_cmd }, {
    cwd = root,
    detach = true,
    on_exit = function(_, code)
      if code ~= 0 then
        vim.schedule(function()
          local log = read_log(log_file)
          vim.notify(tool .. " falló (código " .. code .. "):\n" .. table.concat(log, "\n"), vim.log.levels.ERROR)
        end)
      end
    end,
  })

  vim.notify("Iniciando " .. tool .. " en modo debug...", vim.log.levels.INFO)
  attach_when_ready(tool, log_file)
end

-- jdtls 1.63+ (snapshot de mason) exige JDK 25+ para arrancar: sus bundles
-- de Eclipse declaran Require-Capability osgi.ee=JavaSE 25. Si se lanza con
-- Java 21 falla con "Application org.eclipse.jdt.ls.core.id1 could not be found
-- in the registry" y el cliente LSP muere sin avisar en Neovim.
local JDTLS_JAVA_HOME = vim.fn.expand "~/.sdkman/candidates/java/25.0.5.0+8-tem"
-- JDK que usan los proyectos para compilar/ejecutar (independiente del anterior).
local PROJECT_JAVA_HOME = vim.fn.expand "~/.sdkman/candidates/java/21.0.7-tem"

local config = {
  cmd = {
    "env",
    "JAVA_HOME=" .. JDTLS_JAVA_HOME,
    vim.fn.expand "~/.local/share/nvim/mason/bin/jdtls",
  },
  root_dir = jdtls.setup.find_root { ".git", "mvnw", "gradlew", "pom.xml", "build.gradle" },
  settings = {
    java = {
      configuration = {
        runtimes = {
          {
            name = "JavaSE-21",
            path = PROJECT_JAVA_HOME,
          },
          {
            name = "JavaSE-25",
            path = JDTLS_JAVA_HOME,
          },
        },
      },
    },
  },

  -- ADD bundles here
  init_options = {
    bundles = bundles,
  },

  on_attach = function(client, bufnr)
    client.server_capabilities.semanticTokensProvider = nil
    -- DAP: solo si hay un proyecto real (en archivos sueltos falla con
    -- "Could not resolve java executable: Index 1 out of bounds")
    local root = client.config.root_dir or ""
    local has_project = vim.uv.fs_stat(root .. "/pom.xml")
      or vim.uv.fs_stat(root .. "/build.gradle")
      or vim.uv.fs_stat(root .. "/build.gradle.kts")
      or vim.uv.fs_stat(root .. "/gradlew")
    if has_project then
      jdtls.setup_dap { hotcodereplace = "auto" }
      require("jdtls.dap").setup_dap_main_class_configs()
    end

    local bufopts = { noremap = true, silent = true, buffer = bufnr }
    vim.keymap.set("n", "K", vim.lsp.buf.hover, bufopts)
    vim.keymap.set("n", "gd", vim.lsp.buf.definition, bufopts)
    vim.keymap.set("n", "gD", vim.lsp.buf.declaration, bufopts)
    vim.keymap.set("n", "gi", vim.lsp.buf.implementation, bufopts)
    vim.keymap.set("n", "gr", vim.lsp.buf.references, bufopts)
    vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, bufopts)
    vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, bufopts)
    vim.keymap.set("n", "<C-k>", vim.lsp.buf.signature_help, bufopts)
    vim.keymap.set("n", "<leader>f", function()
      vim.lsp.buf.format { async = true }
    end, bufopts)

    vim.keymap.set("n", "<leader>jt", function()
      debug_java_test(bufnr)
    end, { desc = "Java: debug test bajo cursor (Maven/Gradle)", buffer = bufnr })
  end,

  capabilities = require("cmp_nvim_lsp").default_capabilities(),
}

local function workspace_for(root_dir)
  return vim.fn.stdpath "data" .. "/jdtls-workspace/" .. root_dir:gsub("[/\\]", "_")
end

local function start_jdtls()
  local file = vim.api.nvim_buf_get_name(0)
  if file == "" then
    return
  end

  -- Raíz de proyecto real (build tool). Sin .git a propósito: un .git suelto
  -- (por ejemplo ~/.git de dotfiles) haría que jdtls tome la carpeta equivocada.
  local root_dir = jdtls.setup.find_root {
    "mvnw",
    "gradlew",
    "pom.xml",
    "build.gradle",
    "build.gradle.kts",
    "settings.gradle",
  }

  -- Archivo suelto: jdtls lo trata como "invisible project" con la carpeta
  -- del archivo como raíz.
  if not root_dir then
    root_dir = vim.fs.dirname(file)
    vim.notify(
      "jdtls: archivo suelto → solo errores de sintaxis. :JavaInitProject para errores completos",
      vim.log.levels.INFO
    )
  end

  -- evitar indexar todo el home si abrís un .java suelto ahí
  if root_dir == vim.env.HOME then
    vim.notify("jdtls: mové el .java a una carpeta propia (no directo en ~)", vim.log.levels.WARN)
    return
  end

  local workspace = workspace_for(root_dir)

  local cfg = vim.deepcopy(config)
  cfg.root_dir = root_dir
  cfg.cmd = vim.list_extend(vim.deepcopy(config.cmd), { "-data", workspace })
  jdtls.start_or_attach(cfg)
end

vim.api.nvim_create_autocmd("FileType", {
  pattern = { "java", "kotlin", "kotlin.kts" },
  callback = function(args)
    local bufnr = args.buf
    local clients = vim.lsp.get_clients { bufnr = bufnr }
    local has_jdtls = false
    for _, client in ipairs(clients) do
      if client.name == "jdtls" then
        has_jdtls = true
        break
      end
    end
    if not has_jdtls then
      start_jdtls()
    end
  end,
})

vim.api.nvim_create_autocmd("BufEnter", {
  pattern = { "*.java", "*.kt", "*.kts" },
  callback = function(args)
    local ft = vim.bo[args.buf].filetype
    if ft == "java" or ft == "kotlin" or ft == "kotlin.kts" then
      start_jdtls()
    end
  end,
})

-- :JavaInitProject
-- jdtls silencia los errores de tipos (variables no definidas, etc.) en archivos
-- sueltos. Este comando crea un pom.xml mínimo en la carpeta del archivo para que
-- jdtls lo importe como proyecto Maven y reporte todos los errores.
vim.api.nvim_create_user_command("JavaInitProject", function()
  local file = vim.api.nvim_buf_get_name(0)
  if file == "" then
    return
  end
  local dir = vim.fs.dirname(file)
  if dir == vim.env.HOME then
    vim.notify("Mové el archivo a una carpeta propia (no directo en ~)", vim.log.levels.WARN)
    return
  end
  local pom = dir .. "/pom.xml"
  if vim.uv.fs_stat(pom) then
    vim.notify("Ya existe " .. pom, vim.log.levels.WARN)
    return
  end

  vim.fn.writefile({
    '<project xmlns="http://maven.apache.org/POM/4.0.0">',
    "  <modelVersion>4.0.0</modelVersion>",
    "  <groupId>scratch</groupId>",
    "  <artifactId>" .. vim.fn.fnamemodify(dir, ":t"):gsub("[^%w%-]", "-") .. "</artifactId>",
    "  <version>1</version>",
    "  <properties>",
    "    <maven.compiler.source>21</maven.compiler.source>",
    "    <maven.compiler.target>21</maven.compiler.target>",
    "    <project.build.sourceEncoding>UTF-8</project.build.sourceEncoding>",
    "  </properties>",
    "  <build>",
    "    <sourceDirectory>.</sourceDirectory>",
    "  </build>",
    "</project>",
  }, pom)

  -- reiniciar jdtls para esta carpeta con el workspace limpio
  for _, client in ipairs(vim.lsp.get_clients { name = "jdtls" }) do
    client.stop()
  end
  vim.defer_fn(function()
    vim.fn.delete(workspace_for(dir), "rf")
    start_jdtls()
    vim.notify("pom.xml creado en " .. dir .. ". jdtls está importando el proyecto…", vim.log.levels.INFO)
  end, 1000)
end, { desc = "Crear pom.xml mínimo para un .java suelto" })
