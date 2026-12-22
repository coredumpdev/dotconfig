-- Syntax highlighting + girinti (nvim-treesitter main dalı)
local parsers = {
  "rust", "c", "cpp", "javascript", "typescript", "tsx", "go", "gomod", "gosum", "gowork",
  "java", "python", "lua", "luadoc", "vim", "vimdoc", "query", "bash", "json", "yaml", "toml",
  "html", "css", "markdown", "markdown_inline", "regex", "diff", "gitcommit", "make", "cmake", "dockerfile",
}

return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").setup({})
      require("nvim-treesitter").install(parsers)

      vim.api.nvim_create_autocmd("FileType", {
        callback = function(args)
          if pcall(vim.treesitter.start, args.buf) then
            vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })
    end,
  },
}
