vim.o.tabstop = 4

vim.cmd "compiler maven"
-- Use the project's own Maven, its errors are read the same way
vim.bo.makeprg = "./mvnw --batch-mode"
