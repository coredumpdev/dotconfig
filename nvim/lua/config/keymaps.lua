local map = vim.keymap.set

map("n", "<Esc>", "<cmd>nohlsearch<CR>")
map("n", "<leader>w", "<cmd>w<CR>", { desc = "Kaydet" })
map("n", "<leader>q", "<cmd>q<CR>", { desc = "Çık" })

-- Pencereler arası geçiş
map("n", "<C-h>", "<C-w>h", { desc = "Sol pencere" })
map("n", "<C-j>", "<C-w>j", { desc = "Alt pencere" })
map("n", "<C-k>", "<C-w>k", { desc = "Üst pencere" })
map("n", "<C-l>", "<C-w>l", { desc = "Sağ pencere" })

-- Buffer'lar
map("n", "<S-l>", "<cmd>bnext<CR>", { desc = "Sonraki buffer" })
map("n", "<S-h>", "<cmd>bprevious<CR>", { desc = "Önceki buffer" })
map("n", "<leader>bd", "<cmd>bdelete<CR>", { desc = "Buffer'ı kapat" })

-- Seçili satırları taşı
map("v", "J", ":m '>+1<CR>gv=gv", { desc = "Satırı aşağı taşı" })
map("v", "K", ":m '<-2<CR>gv=gv", { desc = "Satırı yukarı taşı" })
map("v", "<", "<gv")
map("v", ">", ">gv")

-- Diagnostics
map("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Satırdaki hatayı göster" })
map("n", "[d", function() vim.diagnostic.jump({ count = -1, float = true }) end, { desc = "Önceki hata" })
map("n", "]d", function() vim.diagnostic.jump({ count = 1, float = true }) end, { desc = "Sonraki hata" })

-- Tüm kısayollar ekranı
map("n", "<leader>?", function() require("config.cheatsheet").open() end, { desc = "Tüm kısayollar" })
vim.api.nvim_create_user_command("Kisayollar", function() require("config.cheatsheet").open() end, {})
