-- Mason ile kurulacak her şey (LSP + formatter)
local tools = {
  -- LSP
  "lua-language-server",
  "rust-analyzer",
  "clangd",
  "typescript-language-server",
  "eslint-lsp",
  "gopls",
  -- jdtls: Homebrew ile kurulu (brew install jdtls), Mason sürümü kırık
  "basedpyright",
  "ruff",
  -- Formatter
  "stylua",
  "prettierd",
  "clang-format",
  "goimports",
  "google-java-format",
  -- Debugger (DAP)
  "codelldb",
  "delve",
  "debugpy",
  "js-debug-adapter",
  "java-debug-adapter",
  "java-test",
}

-- nvim-lspconfig içindeki isimler
local servers = {
  "lua_ls",
  "rust_analyzer",
  "clangd",
  "ts_ls",
  "eslint",
  "gopls",
  "jdtls",
  "basedpyright",
  "ruff",
}

return {
  { "mason-org/mason.nvim", cmd = "Mason", build = ":MasonUpdate", opts = { ui = { border = "rounded" } } },
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    dependencies = { "mason-org/mason.nvim" },
    event = "VeryLazy",
    opts = { ensure_installed = tools, run_on_start = true },
  },

  -- Lua dosyalarında Neovim API'si tanınsın
  { "folke/lazydev.nvim", ft = "lua", opts = { library = { { path = "${3rd}/luv/library", words = { "vim%.uv" } } } } },

  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = { "mason-org/mason.nvim", "saghen/blink.cmp", "mfussenegger/nvim-jdtls" },
    config = function()
      -- Mason binary'leri PATH'te olsun
      require("mason").setup({ ui = { border = "rounded" } })

      -- jdtls için JDK (shell'den bağımsız çalışsın)
      local brew_jdk = "/opt/homebrew/opt/openjdk/libexec/openjdk.jdk/Contents/Home"
      if (vim.env.JAVA_HOME == nil or vim.env.JAVA_HOME == "") and vim.uv.fs_stat(brew_jdk) then
        vim.env.JAVA_HOME = brew_jdk
        vim.env.PATH = brew_jdk .. "/bin:" .. vim.env.PATH
      end

      vim.lsp.config("*", {
        capabilities = require("blink.cmp").get_lsp_capabilities(),
      })

      vim.lsp.config("clangd", {
        cmd = { "clangd", "--background-index", "--clang-tidy", "--header-insertion=iwyu",
          "--completion-style=detailed", "--function-arg-placeholders=1" },
      })

      vim.lsp.config("rust_analyzer", {
        settings = {
          ["rust-analyzer"] = {
            cargo = { allFeatures = true },
            check = { command = "clippy" },
          },
        },
      })

      vim.lsp.config("gopls", {
        settings = {
          gopls = {
            gofumpt = false,
            staticcheck = true,
            usePlaceholders = true,
            analyses = { unusedparams = true },
            hints = { parameterNames = true, assignVariableTypes = true, compositeLiteralFields = true },
          },
        },
      })

      vim.lsp.config("basedpyright", {
        settings = {
          basedpyright = {
            analysis = { typeCheckingMode = "standard" },
          },
        },
      })

      -- Java: debug + test eklentileri (Mason'daki java-debug-adapter / java-test)
      local mason_pkgs = vim.fn.stdpath("data") .. "/mason/packages"
      local bundles = vim.fn.glob(mason_pkgs .. "/java-debug-adapter/extension/server/com.microsoft.java.debug.plugin-*.jar", true, true)
      for _, jar in ipairs(vim.fn.glob(mason_pkgs .. "/java-test/extension/server/*.jar", true, true)) do
        local name = vim.fn.fnamemodify(jar, ":t")
        if name ~= "com.microsoft.java.test.runner-jar-with-dependencies.jar" and name ~= "jacocoagent.jar" then
          table.insert(bundles, jar)
        end
      end
      vim.lsp.config("jdtls", {
        init_options = {
          bundles = bundles,
          extendedClientCapabilities = require("jdtls").extendedClientCapabilities,
        },
      })

      vim.lsp.config("lua_ls", {
        settings = { Lua = { completion = { callSnippet = "Replace" } } },
      })

      vim.lsp.enable(servers)

      -- LSP bağlanınca kısayollar
      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(args)
          local buf = args.buf
          local client = vim.lsp.get_client_by_id(args.data.client_id)
          local map = function(lhs, rhs, desc, mode)
            vim.keymap.set(mode or "n", lhs, rhs, { buffer = buf, desc = desc })
          end
          local tb = function(name) return function() require("telescope.builtin")[name]() end end

          map("gd", tb("lsp_definitions"), "Tanıma git")
          map("gD", vim.lsp.buf.declaration, "Bildirime git")
          map("gR", tb("lsp_references"), "Referanslar")
          map("gI", tb("lsp_implementations"), "Implementasyonlar")
          map("gy", tb("lsp_type_definitions"), "Tip tanımı")
          map("K", function() vim.lsp.buf.hover() end, "Dokümantasyon")
          map("<C-k>", vim.lsp.buf.signature_help, "İmza yardımı", "i")
          map("<leader>ca", vim.lsp.buf.code_action, "Code action", { "n", "v" })
          map("<leader>cr", vim.lsp.buf.rename, "Yeniden adlandır")
          map("<leader>cl", "<cmd>checkhealth vim.lsp<cr>", "LSP bilgisi")

          if client and client:supports_method("textDocument/inlayHint") then
            map("<leader>ch", function()
              vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = buf }), { bufnr = buf })
            end, "Inlay hint aç/kapa")
          end

          -- Kelimenin diğer kullanımlarını vurgula
          if client and client:supports_method("textDocument/documentHighlight") then
            local grp = vim.api.nvim_create_augroup("lsp-highlight-" .. buf, { clear = true })
            vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, { buffer = buf, group = grp, callback = vim.lsp.buf.document_highlight })
            vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, { buffer = buf, group = grp, callback = vim.lsp.buf.clear_references })
          end

          -- Java: debugger'ı bağla ve main class'ları debug listesine ekle
          if client and client.name == "jdtls" then
            require("jdtls").setup_dap({ hotcodereplace = "auto" })
            require("jdtls.dap").setup_dap_main_class_configs()
          end

          -- ruff hover'ı basedpyright'a bırak
          if client and client.name == "ruff" then
            client.server_capabilities.hoverProvider = false
          end
        end,
      })
    end,
  },
}
