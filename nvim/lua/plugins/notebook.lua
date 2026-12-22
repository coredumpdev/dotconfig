-- jupynvim: .ipynb dosyalarını Neovim içinde notebook olarak açar (hücreler, çıktılar, resimler)
-- https://github.com/sheng-tse/jupynvim
return {
  {
    "sheng-tse/jupynvim",
    build = function(plugin)
      dofile(plugin.dir .. "/lua/jupynvim/install.lua").run(plugin)
    end,
    opts = {},
  },
}
