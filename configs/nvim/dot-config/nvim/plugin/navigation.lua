vim.pack.add({"https://github.com/folke/snacks.nvim"})

local snacks = require("snacks")
snacks.setup({
   picker = {
      layout = {
         preset = "ivy_split"
      }
   }
})

local picker = snacks.picker
local map = vim.keymap.set
map("n", "<leader><leader>", function() picker.smart() end)
map("n", "<leader>fb", function() picker.buffers() end)
map("n", "<leader>fg", function() picker.grep() end)
map("n", "<leader>fh", function() picker.help() end)
map("n", "<leader>fk", function() picker.keymaps() end)
map("n", "<leader>fd", function() picker.diagnostics_buffer() end)
map("n", "<leader>fD", function() picker.diagnostics() end)
map("n", "<leader>fs", function() picker.lsp_symbols() end)
map("n", "<leader>ff", function()
   if vim.fs.root(0, ".git") == nil then
      picker.files()
   else
      picker.git_files()
   end
end)
map("n", "<leader>cd", function()
   picker.projects({
      dev = {"~/Projects"},
      patterns = {".git", "pom.xml", "package.json"},
      max_depth = 4,
   })
end)

map("n", "gO", function() picker.lsp_symbols() end)
map("n", "grr", function() picker.lsp_references() end)
map("n", "<c-w>D", function() picker.diagnostics() end)
