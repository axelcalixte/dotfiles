vim.pack.add { "https://github.com/nvim-treesitter/nvim-treesitter" }
vim.pack.add { "https://github.com/nvim-treesitter/nvim-treesitter-context" }
vim.pack.add { "https://github.com/nvim-treesitter/nvim-treesitter-textobjects" }

-- folds
vim.wo.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
vim.wo.foldmethod = 'expr'

-- indentation, provided by nvim-treesitter
vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"

