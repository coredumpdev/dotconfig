-- Debugger: Rust/C/C++ (codelldb), Go (delve), Python (debugpy), JS/TS (js-debug), Java (java-debug)
local mason = vim.fn.stdpath("data") .. "/mason"

return {
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      { "rcarriga/nvim-dap-ui", dependencies = { "nvim-neotest/nvim-nio" } },
      "theHamsta/nvim-dap-virtual-text",
      "leoluz/nvim-dap-go",
      "mfussenegger/nvim-dap-python",
    },
    keys = {
      { "<F5>", function() require("dap").continue() end, desc = "Debug: başlat/devam" },
      { "<F10>", function() require("dap").step_over() end, desc = "Debug: step over" },
      { "<F11>", function() require("dap").step_into() end, desc = "Debug: step into" },
      { "<F12>", function() require("dap").step_out() end, desc = "Debug: step out" },
      { "<leader>dc", function() require("dap").continue() end, desc = "Başlat / devam" },
      { "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "Breakpoint aç/kapa" },
      { "<leader>dB", function() require("dap").set_breakpoint(vim.fn.input("Koşul: ")) end, desc = "Koşullu breakpoint" },
      { "<leader>dL", function() require("dap").set_breakpoint(nil, nil, vim.fn.input("Log mesajı: ")) end, desc = "Logpoint" },
      { "<leader>do", function() require("dap").step_over() end, desc = "Step over" },
      { "<leader>di", function() require("dap").step_into() end, desc = "Step into" },
      { "<leader>dO", function() require("dap").step_out() end, desc = "Step out" },
      { "<leader>dC", function() require("dap").run_to_cursor() end, desc = "İmlece kadar çalıştır" },
      { "<leader>dl", function() require("dap").run_last() end, desc = "Son debug'ı tekrar çalıştır" },
      { "<leader>dp", function() require("dap").pause() end, desc = "Duraklat" },
      { "<leader>dt", function() require("dap").terminate() end, desc = "Durdur" },
      { "<leader>dr", function() require("dap").repl.toggle() end, desc = "REPL" },
      { "<leader>du", function() require("dapui").toggle() end, desc = "Debug arayüzü aç/kapa" },
      { "<leader>de", function() require("dapui").eval() end, mode = { "n", "v" }, desc = "İfadeyi değerlendir" },
      { "<leader>dx", function() require("dap").clear_breakpoints() end, desc = "Tüm breakpoint'leri sil" },
      { "<leader>dT", function()
          local ft = vim.bo.filetype
          if ft == "go" then require("dap-go").debug_test()
          elseif ft == "python" then require("dap-python").test_method()
          elseif ft == "java" then require("jdtls").test_nearest_method()
          else vim.notify("Bu dil için test debug yok: " .. ft) end
        end, desc = "En yakın testi debug et" },
    },
    config = function()
      local dap, dapui = require("dap"), require("dapui")

      -- Görünüm
      vim.api.nvim_set_hl(0, "DapStoppedLine", { default = true, link = "Visual" })
      local signs = {
        DapBreakpoint = { " ", "DiagnosticError" },
        DapBreakpointCondition = { " ", "DiagnosticWarn" },
        DapLogPoint = { "◆ ", "DiagnosticInfo" },
        DapStopped = { "󰁕 ", "DiagnosticWarn", "DapStoppedLine" },
        DapBreakpointRejected = { " ", "DiagnosticHint" },
      }
      for name, s in pairs(signs) do
        vim.fn.sign_define(name, { text = s[1], texthl = s[2], linehl = s[3], numhl = s[3] })
      end

      dapui.setup()
      require("nvim-dap-virtual-text").setup({})
      dap.listeners.after.event_initialized["dapui"] = function() dapui.open() end
      dap.listeners.before.event_terminated["dapui"] = function() dapui.close() end
      dap.listeners.before.event_exited["dapui"] = function() dapui.close() end

      -- Rust / C / C++ : codelldb
      dap.adapters.codelldb = {
        type = "server",
        port = "${port}",
        executable = { command = mason .. "/bin/codelldb", args = { "--port", "${port}" } },
      }
      local function pick_program()
        local cwd = vim.fn.getcwd()
        local default = cwd .. "/"
        if vim.bo.filetype == "rust" or vim.uv.fs_stat(cwd .. "/Cargo.toml") then
          default = cwd .. "/target/debug/" .. vim.fn.fnamemodify(cwd, ":t")
        elseif vim.uv.fs_stat(cwd .. "/build") then
          default = cwd .. "/build/"
        end
        return vim.fn.input("Çalıştırılabilir dosya: ", default, "file")
      end
      local function build_then(cmd)
        return function()
          if cmd and vim.fn.filereadable("Cargo.toml") == 1 then
            vim.notify("cargo build...")
            local out = vim.fn.system(cmd)
            if vim.v.shell_error ~= 0 then vim.notify(out, vim.log.levels.ERROR) return dap.ABORT end
          end
          return pick_program()
        end
      end
      local lldb = {
        {
          name = "Başlat (programı seç)",
          type = "codelldb",
          request = "launch",
          program = build_then(nil),
          cwd = "${workspaceFolder}",
          stopOnEntry = false,
        },
        {
          name = "Başlat (argümanlarla)",
          type = "codelldb",
          request = "launch",
          program = build_then(nil),
          args = function() return vim.split(vim.fn.input("Argümanlar: "), " ", { trimempty = true }) end,
          cwd = "${workspaceFolder}",
        },
        {
          name = "Çalışan sürece bağlan",
          type = "codelldb",
          request = "attach",
          pid = require("dap.utils").pick_process,
          cwd = "${workspaceFolder}",
        },
      }
      dap.configurations.c = lldb
      dap.configurations.cpp = lldb
      dap.configurations.rust = vim.list_extend({
        {
          name = "cargo build + başlat",
          type = "codelldb",
          request = "launch",
          program = build_then("cargo build"),
          cwd = "${workspaceFolder}",
        },
      }, vim.deepcopy(lldb))

      -- Go : delve
      require("dap-go").setup({ delve = { path = mason .. "/bin/dlv" } })

      -- Python : debugpy (projede .venv varsa onun python'u kullanılır)
      require("dap-python").setup(mason .. "/packages/debugpy/venv/bin/python")
      dap.configurations.python = dap.configurations.python or {}
      for _, c in ipairs(dap.configurations.python) do
        c.pythonPath = c.pythonPath or function()
          local cwd = vim.fn.getcwd()
          for _, p in ipairs({ ".venv/bin/python", "venv/bin/python" }) do
            if vim.fn.executable(cwd .. "/" .. p) == 1 then return cwd .. "/" .. p end
          end
          if vim.env.VIRTUAL_ENV then return vim.env.VIRTUAL_ENV .. "/bin/python" end
          return vim.fn.exepath("python3")
        end
      end

      -- JavaScript / TypeScript : vscode-js-debug
      for _, adapter in ipairs({ "pwa-node", "node" }) do
        dap.adapters[adapter] = {
          type = "server",
          host = "localhost",
          port = "${port}",
          executable = { command = mason .. "/bin/js-debug-adapter", args = { "${port}" } },
        }
      end
      for _, ft in ipairs({ "javascript", "typescript", "javascriptreact", "typescriptreact" }) do
        dap.configurations[ft] = {
          {
            name = "Bu dosyayı Node ile çalıştır",
            type = "pwa-node",
            request = "launch",
            program = "${file}",
            cwd = "${workspaceFolder}",
            sourceMaps = true,
            skipFiles = { "<node_internals>/**", "**/node_modules/**" },
          },
          {
            name = "Node sürecine bağlan (--inspect)",
            type = "pwa-node",
            request = "attach",
            processId = require("dap.utils").pick_process,
            cwd = "${workspaceFolder}",
            sourceMaps = true,
          },
        }
      end
      -- Java: jdtls bağlanınca plugins/lsp.lua içinde kuruluyor (nvim-jdtls)
    end,
  },

  -- Java debug/test yardımcıları (jdtls'in komutlarını kullanır)
  { "mfussenegger/nvim-jdtls", lazy = true },
}
