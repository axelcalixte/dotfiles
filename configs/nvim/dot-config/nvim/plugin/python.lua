vim.pack.add({"https://github.com/neovim/nvim-lspconfig"})

-- Settings are in lsp/pylsp.lua
if vim.fn.executable("pylsp") == 1 then
   vim.lsp.enable("pylsp")
end
