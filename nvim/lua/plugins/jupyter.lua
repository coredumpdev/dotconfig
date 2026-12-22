-- Jupyter: jupynium.nvim
-- *.ju.py dosyasını Neovim'de yaz, notebook Firefox'ta canlı açılsın (tek yönlü: Neovim → tarayıcı)
local venv = vim.fn.expand("~/.virtualenvs/jupynium")

return {
  {
    "kiyoon/jupynium.nvim",
    build = "uv pip install . --python=$HOME/.virtualenvs/jupynium/bin/python",
    ft = "python",
    cmd = {
      "JupyniumStartAndAttachToServer", "JupyniumAttachToServer", "JupyniumStartSync",
      "JupyniumLoadFromIpynbTab", "JupyniumLoadFromIpynbTabAndStartSync",
    },
    keys = {
      { "<leader>jS", "<cmd>JupyniumStartAndAttachToServer<cr>", desc = "Jupyter sunucusunu başlat + Firefox'u aç" },
      { "<leader>jy", "<cmd>JupyniumStartSync<cr>", desc = "Bu dosyayı notebook ile eşitle" },
    },
    opts = {
      python_host = venv .. "/bin/python",
      jupyter_command = venv .. "/bin/jupyter",
      default_notebook_URL = "localhost:8888/nbclassic",
      auto_attach_to_server = { enable = true, file_pattern = { "*.ju.*" } },
      auto_start_sync = { enable = false, file_pattern = { "*.ju.*" } },
      use_default_keybindings = false, -- Space c… kod kısayollarıyla çakışmasın; aşağıda Space j… altında
      textobjects = { use_default_keybindings = true }, -- [j ]j aj ij
    },
    config = function(_, opts)
      -- macOS 27: Firefox, terminale izin verilmedikçe ~/Library/Application Support/Firefox'u
      -- okuyamıyor ve "Could not find profile folder" deyip kapanıyor (Mozilla bug 2078511).
      -- Firefox'un veri klasörünü korumasız bir yere yönlendir.
      if vim.fn.has("mac") == 1 and not vim.env.MOZ_APP_DATA then
        local appdata = vim.fn.stdpath("data") .. "/jupynium/firefox-appdata"
        vim.fn.mkdir(appdata, "p")
        vim.env.MOZ_APP_DATA = appdata
      end

      require("jupynium").setup(opts)

      vim.api.nvim_create_autocmd({ "BufWinEnter" }, {
        pattern = "*.ju.*",
        callback = function(args)
          local map = function(mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, { buffer = args.buf, desc = desc })
          end
          map({ "n", "x" }, "<leader>x", "<cmd>JupyniumExecuteSelectedCells<cr>", "Hücreyi çalıştır")
          map({ "n", "x" }, "<leader>jx", "<cmd>JupyniumExecuteSelectedCells<cr>", "Hücreyi çalıştır")
          map({ "n", "x" }, "<leader>jc", "<cmd>JupyniumClearSelectedCellsOutputs<cr>", "Hücre çıktısını temizle")
          map({ "n", "x" }, "<leader>jo", "<cmd>JupyniumToggleSelectedCellsOutputsScroll<cr>", "Çıktı kaydırmayı aç/kapa")
          map("n", "<leader>jh", "<cmd>JupyniumKernelHover<cr>", "Değişkeni incele (kernel)")
          map("n", "<leader>js", "<cmd>JupyniumScrollToCell<cr>", "Notebook'ta hücreye git")
          map("n", "<leader>jO", "<cmd>JupyniumScrollToOutput<cr>", "Notebook'ta çıktıya git")
          map("n", "<leader>jr", "<cmd>JupyniumKernelRestart<cr>", "Kernel'i yeniden başlat")
          map("n", "<leader>ji", "<cmd>JupyniumKernelInterrupt<cr>", "Kernel'i durdur (interrupt)")
          map("n", "<leader>jk", "<cmd>JupyniumKernelSelect<cr>", "Kernel seç")
          map("n", "<leader>jw", "<cmd>JupyniumSaveIpynb<cr>", "Notebook'u kaydet")
          map("n", "<leader>jd", "<cmd>JupyniumDownloadIpynb<cr>", ".ipynb olarak indir")
          map("n", "<leader>jt", "<cmd>JupyniumKernelOpenInTerminal<cr>", "Kernel'e terminalden bağlan")
          map("n", "<PageUp>", "<cmd>JupyniumScrollUp<cr>", "Notebook'u yukarı kaydır")
          map("n", "<PageDown>", "<cmd>JupyniumScrollDown<cr>", "Notebook'u aşağı kaydır")
        end,
      })

      -- Hücre ayraçlarını belirgin yap
      vim.api.nvim_set_hl(0, "JupyniumCodeCellSeparator", { link = "CursorLine" })
      vim.api.nvim_set_hl(0, "JupyniumMarkdownCellSeparator", { link = "CursorLine" })
      vim.api.nvim_set_hl(0, "JupyniumMarkdownCellContent", { link = "CursorLine" })
      vim.api.nvim_set_hl(0, "JupyniumMagicCommand", { link = "Keyword" })
    end,
  },
}
