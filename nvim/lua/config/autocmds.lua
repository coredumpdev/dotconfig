local au = vim.api.nvim_create_autocmd

-- Kopyalanan metni kısa süre vurgula
au("TextYankPost", {
  callback = function() vim.hl.on_yank() end,
})

-- Dile göre girinti
au("FileType", {
  pattern = { "javascript", "typescript", "javascriptreact", "typescriptreact", "json", "lua", "html", "css", "yaml" },
  callback = function()
    vim.bo.shiftwidth = 2
    vim.bo.tabstop = 2
  end,
})
au("FileType", {
  pattern = { "go", "make" },
  callback = function()
    vim.bo.expandtab = false
  end,
})
