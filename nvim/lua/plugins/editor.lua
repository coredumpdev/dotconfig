return {
  -- Dosya arama, metin arama (grep), sembol arama
  {
    "nvim-telescope/telescope.nvim",
    cmd = "Telescope",
    dependencies = {
      "nvim-lua/plenary.nvim",
      { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
      "nvim-telescope/telescope-ui-select.nvim",
    },
    keys = {
      { "<leader><space>", "<cmd>Telescope find_files<cr>", desc = "Dosya bul" },
      { "<leader>ff", "<cmd>Telescope find_files<cr>", desc = "Dosya bul" },
      { "<leader>fa", "<cmd>Telescope find_files hidden=true no_ignore=true<cr>", desc = "Dosya bul (gizli dahil)" },
      { "<leader>fg", "<cmd>Telescope live_grep<cr>", desc = "Projede metin ara (grep)" },
      { "<leader>fw", "<cmd>Telescope grep_string<cr>", mode = { "n", "v" }, desc = "İmleçteki kelimeyi projede ara" },
      { "<leader>/", "<cmd>Telescope current_buffer_fuzzy_find<cr>", desc = "Bu dosyada ara" },
      { "<leader>fb", "<cmd>Telescope buffers<cr>", desc = "Açık buffer'lar" },
      { "<leader>fr", "<cmd>Telescope oldfiles<cr>", desc = "Son açılan dosyalar" },
      { "<leader>fh", "<cmd>Telescope help_tags<cr>", desc = "Yardım" },
      { "<leader>fk", "<cmd>Telescope keymaps<cr>", desc = "Kısayollar" },
      { "<leader>fd", "<cmd>Telescope diagnostics<cr>", desc = "Hatalar (proje)" },
      { "<leader>fs", "<cmd>Telescope lsp_document_symbols<cr>", desc = "Semboller (dosya)" },
      { "<leader>fS", "<cmd>Telescope lsp_dynamic_workspace_symbols<cr>", desc = "Semboller (proje)" },
      { "<leader>f.", "<cmd>Telescope resume<cr>", desc = "Son aramaya dön" },
      { "<leader>gs", "<cmd>Telescope git_status<cr>", desc = "Git status" },
    },
    config = function()
      local telescope = require("telescope")
      telescope.setup({
        defaults = {
          path_display = { "truncate" },
          sorting_strategy = "ascending",
          layout_config = { prompt_position = "top" },
          file_ignore_patterns = { "%.git/", "node_modules/", "target/", "build/" },
        },
        pickers = {
          find_files = { hidden = true },
        },
        extensions = {
          ["ui-select"] = { require("telescope.themes").get_dropdown() },
        },
      })
      telescope.load_extension("fzf")
      telescope.load_extension("ui-select")
    end,
  },

  -- Projede bul & değiştir
  {
    "MagicDuck/grug-far.nvim",
    cmd = "GrugFar",
    keys = {
      { "<leader>sr", function() require("grug-far").open() end, desc = "Projede bul & değiştir" },
      { "<leader>sw", function() require("grug-far").open({ prefills = { search = vim.fn.expand("<cword>") } }) end, desc = "Kelimeyi projede değiştir" },
    },
    opts = {},
  },

  -- Dosya ağacı
  {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    cmd = "Neotree",
    dependencies = { "nvim-lua/plenary.nvim", "MunifTanjim/nui.nvim", "nvim-tree/nvim-web-devicons" },
    keys = {
      { "<leader>e", "<cmd>Neotree toggle reveal<cr>", desc = "Dosya ağacı" },
    },
    opts = {
      filesystem = {
        follow_current_file = { enabled = true },
        filtered_items = { hide_dotfiles = false, hide_gitignored = false },
        use_libuv_file_watcher = true,
      },
      window = { width = 32 },
    },
  },

  -- Git işaretleri
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      on_attach = function(buf)
        local gs = require("gitsigns")
        local map = function(l, r, d) vim.keymap.set("n", l, r, { buffer = buf, desc = d }) end
        map("]h", function() gs.nav_hunk("next") end, "Sonraki değişiklik")
        map("[h", function() gs.nav_hunk("prev") end, "Önceki değişiklik")
        map("<leader>gp", gs.preview_hunk, "Değişikliği önizle")
        map("<leader>gr", gs.reset_hunk, "Değişikliği geri al")
        map("<leader>gb", gs.blame_line, "Blame")
      end,
    },
  },

  { "windwp/nvim-autopairs", event = "InsertEnter", opts = {} },
  { "folke/todo-comments.nvim", event = { "BufReadPost", "BufNewFile" }, dependencies = { "nvim-lua/plenary.nvim" }, opts = {} },
}
