local java_mappings = require("other-java")

local mappings = { "angular" }
vim.list_extend(mappings, java_mappings)

require("other-nvim").setup({
	mappings = mappings,
	rememberBuffers = false,
})

vim.keymap.set("n", "<leader>o", "<cmd>:Other<CR>")
vim.keymap.set("n", "<leader>ot", "<cmd>:Other test<CR>")
vim.keymap.set("n", "<leader>oi", "<cmd>:Other impl<CR>")
