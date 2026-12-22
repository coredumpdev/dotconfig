-- Tüm kısayolları gösteren pencere:  <Space>?  veya  :Kisayollar
local M = {}

local sections = {
  { "Genel", {
    { "Space", "Leader tuşu (bekle → menü)" },
    { "Space ?", "Bu ekran" },
    { "Space w", "Kaydet" },
    { "Space q", "Çık" },
    { "Esc", "Arama vurgusunu temizle" },
    { "Ctrl h/j/k/l", "Pencereler arası geç" },
    { "Shift h / l", "Önceki / sonraki dosya" },
    { "Space bd", "Dosyayı (buffer) kapat" },
    { "gcc / gc", "Satırı / seçimi yorum yap" },
    { "J / K (visual)", "Seçili satırları taşı" },
    { "< / > (visual)", "Girinti azalt / artır" },
  } },
  { "Arama", {
    { "Space Space", "Dosya bul" },
    { "Space ff", "Dosya bul" },
    { "Space fa", "Dosya bul (gizli dahil)" },
    { "Space fg", "Tüm projede kelime ara" },
    { "Space fw", "İmleçteki kelimeyi ara" },
    { "Space /", "Bu dosyada ara" },
    { "Space fr", "Son açılan dosyalar" },
    { "Space fb", "Açık dosyalar" },
    { "Space f.", "Son aramaya dön" },
    { "Space fs / fS", "Semboller (dosya / proje)" },
    { "Space fh / fk", "Yardım / kısayol ara" },
    { "Space sr", "Projede bul & değiştir" },
    { "Space sw", "Kelimeyi projede değiştir" },
  } },
  { "Arama penceresi içinde", {
    { "Ctrl n / p", "Aşağı / yukarı" },
    { "Enter", "Aç" },
    { "Ctrl v / x", "Dikey / yatay bölüp aç" },
    { "Ctrl q", "Sonuçları quickfix'e at" },
    { "Esc", "Kapat" },
  } },
  { "Dosya ağacı", {
    { "Space e", "Dosya ağacını aç/kapat" },
    { "a", "Yeni dosya (/ ile klasör)" },
    { "d / r", "Sil / yeniden adlandır" },
    { "c / m", "Kopyala / taşı" },
    { "H", "Gizli dosyaları göster" },
    { "?", "Ağacın tüm kısayolları" },
  } },
  { "Kod (LSP)", {
    { "gd", "Tanıma git" },
    { "gD", "Bildirime git" },
    { "gR", "Referanslar" },
    { "gI", "Implementasyonlar" },
    { "gy", "Tip tanımı" },
    { "K", "Dokümantasyon" },
    { "Ctrl k (insert)", "Fonksiyon imzası" },
    { "Ctrl o / Ctrl i", "Geri / ileri git" },
    { "Space ca", "Code action" },
    { "Space cr", "Yeniden adlandır" },
    { "Space cf", "Formatla" },
    { "Space cF", "Kaydederken format aç/kapa" },
    { "Space ch", "Inlay hint aç/kapa" },
    { "Space cl", "LSP durumu" },
  } },
  { "Otomatik tamamlama", {
    { "Tab / Shift Tab", "Sonraki / önceki öneri" },
    { "Enter", "Öneriyi kabul et" },
    { "Ctrl Space", "Önerileri aç" },
    { "Ctrl e", "Önerileri kapat" },
  } },
  { "Hatalar", {
    { "] d / [ d", "Sonraki / önceki hata" },
    { "Space cd", "Satırdaki hatayı göster" },
    { "Space fd", "Projedeki tüm hatalar" },
  } },
  { "Git", {
    { "] h / [ h", "Sonraki / önceki değişiklik" },
    { "Space gp", "Değişikliği önizle" },
    { "Space gr", "Değişikliği geri al" },
    { "Space gb", "Satırın blame'i" },
    { "Space gs", "Git status" },
  } },
  { "Notebook (*.ipynb)", {
    { "j / k", "Sonraki / önceki hücre" },
    { "Enter / Esc", "Hücreyi düzenle / çık" },
    { "a / b", "Üste / alta hücre ekle" },
    { "dd / yy / p", "Kes / kopyala / yapıştır" },
    { "Shift+Enter", "Çalıştır + sonrakine geç" },
    { "Ctrl+Enter", "Çalıştır, hücrede kal" },
    { "Space nr", "Çalıştır + geç (yedek)" },
    { "Space nR/nA/nB", "Hepsi / üstü / altı çalıştır" },
    { "Space nK", "Kernel seç" },
    { "Space nx / ni", "Kernel restart / durdur" },
    { "Space nm / ny", "Markdown / kod hücresi" },
    { "Space nk / nj", "Hücreyi yukarı / aşağı taşı" },
    { "Space nc / nC", "Çıktıyı / tümünü temizle" },
    { "Space no / nO", "Çıktıyı aç-kısalt / gizle" },
    { "Ctrl+j / Ctrl+k", "Koddan çıktıya / geri" },
    { "] c / [ c", "Sonraki / önceki hücre" },
    { "] i / [ i", "Sonraki / önceki resim" },
  } },
  { "Jupyter (*.ju.py)", {
    { "Space jS", "Sunucuyu başlat + Firefox" },
    { "Space jy", "Dosyayı notebook ile eşitle" },
    { "Space x", "Hücreyi çalıştır" },
    { "Space jc", "Hücre çıktısını temizle" },
    { "Space jh", "Değişkeni incele" },
    { "Space jk", "Kernel seç" },
    { "Space jr / ji", "Kernel restart / durdur" },
    { "Space jw / jd", "Kaydet / .ipynb indir" },
    { "] j / [ j", "Sonraki / önceki hücre" },
    { "vij / vaj", "Hücreyi seç" },
    { "PgUp / PgDn", "Notebook'u kaydır" },
  } },
  { "Debug", {
    { "Space db", "Breakpoint koy/kaldır" },
    { "Space dB", "Koşullu breakpoint" },
    { "F5 / Space dc", "Başlat / devam" },
    { "F10 / Space do", "Step over" },
    { "F11 / Space di", "Step into" },
    { "F12 / Space dO", "Step out" },
    { "Space dC", "İmlece kadar çalıştır" },
    { "Space de", "İfadenin değerini göster" },
    { "Space dT", "Testi debug et" },
    { "Space dl", "Son debug'ı tekrarla" },
    { "Space du", "Debug panelleri" },
    { "Space dr", "Debug REPL" },
    { "Space dx", "Tüm breakpoint'leri sil" },
    { "Space dt", "Durdur" },
  } },
}

local KEY_W, DESC_W, GAP = 18, 28, 3
local COL_W = KEY_W + DESC_W

-- Bir bölümü satırlara çevir: { text, kind } (kind: title | item | blank)
local function render_section(sec)
  local out = { { " " .. sec[1], "title" }, { " " .. string.rep("─", COL_W - 1), "rule" } }
  for _, it in ipairs(sec[2]) do
    local key = it[1]
    local pad = KEY_W - vim.fn.strdisplaywidth(key) - 1
    table.insert(out, { " " .. key .. string.rep(" ", math.max(pad, 1)) .. it[2], "item", #key + 1 })
  end
  table.insert(out, { "", "blank" })
  return out
end

-- Bölümleri n sütuna, sırayı koruyup yükseklikleri dengeleyerek dağıt
local function layout(ncols)
  local rendered, total = {}, 0
  for _, s in ipairs(sections) do
    local r = render_section(s)
    table.insert(rendered, r)
    total = total + #r
  end
  local target = total / ncols
  local cols, c = { {} }, 1
  for _, r in ipairs(rendered) do
    local h = #cols[c]
    if h > 0 and c < ncols and h + #r / 2 > target then
      c = c + 1
      cols[c] = {}
    end
    vim.list_extend(cols[c], r)
  end
  return cols
end

local function pad_to(s, w)
  return s .. string.rep(" ", math.max(w - vim.fn.strdisplaywidth(s), 0))
end

function M.open()
  local ncols = (vim.o.columns >= COL_W * 3 + GAP * 2 + 4) and 3 or 2
  local cols = layout(ncols)
  local rows = 0
  for _, col in ipairs(cols) do rows = math.max(rows, #col) end
  local lines, marks = {}, {}
  local header = "  Neovim Kısayolları        Leader = Space    ·    kapat: q / Esc    ·    kaydır: j / k"
  table.insert(lines, header)
  table.insert(lines, "")
  for i = 1, rows do
    local text, bytecol = "", 0
    for ci, col in ipairs(cols) do
      local cell = col[i] or { "", "blank" }
      table.insert(marks, { #lines, bytecol, cell })
      local piece = ci < #cols and (pad_to(cell[1], COL_W) .. string.rep(" ", GAP)) or cell[1]
      text = text .. piece
      bytecol = bytecol + #piece
    end
    lines[#lines + 1] = (text:gsub("%s+$", ""))
  end

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].filetype = "kisayollar"

  local ns = vim.api.nvim_create_namespace("kisayollar")
  vim.hl.range(buf, ns, "Title", { 0, 0 }, { 0, #header })
  for _, m in ipairs(marks) do
    local row, col, cell = m[1], m[2], m[3]
    local len = #cell[1]
    if cell[2] == "title" then
      vim.hl.range(buf, ns, "Function", { row, col }, { row, col + len })
    elseif cell[2] == "rule" then
      vim.hl.range(buf, ns, "FloatBorder", { row, col }, { row, col + len })
    elseif cell[2] == "item" then
      vim.hl.range(buf, ns, "Special", { row, col }, { row, col + cell[3] })
    end
  end

  local width = COL_W * ncols + GAP * (ncols - 1) + 2
  local height = math.min(#lines, vim.o.lines - 4)
  local win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = math.min(width, vim.o.columns - 2),
    height = height,
    row = math.max(math.floor((vim.o.lines - height) / 2) - 1, 0),
    col = math.max(math.floor((vim.o.columns - width) / 2), 0),
    style = "minimal",
    border = "rounded",
    title = " Kısayollar ",
    title_pos = "center",
  })
  vim.wo[win].cursorline = false
  vim.wo[win].wrap = false
  for _, k in ipairs({ "q", "<Esc>", "<leader>?" }) do
    vim.keymap.set("n", k, function() vim.api.nvim_win_close(win, true) end, { buffer = buf, nowait = true })
  end
end

return M
