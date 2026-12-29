-- Options for these files are in after/ftplugin/asciidoctor.lua
vim.pack.add({"https://github.com/habamax/vim-asciidoctor"})

vim.api.nvim_create_autocmd("BufWritePost", {
   desc = "Make the PDF",
   group = vim.api.nvim_create_augroup("asciidoc", {}),
   pattern = "*.adoc",
   callback = function()
      if vim.fn.executable("asciidoctor-pdf") == 1 then
         vim.cmd("Asciidoctor2PDF")
      end
   end,
})
