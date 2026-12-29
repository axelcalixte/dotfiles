-- Options and mappings of Neovim itself. Everything with plugins is in plugin/, by topic.

vim.o.number = true
vim.o.relativenumber = true
vim.o.cursorline = true
vim.o.smartcase = true
vim.o.ignorecase = true
vim.opt.path:append("./**")
vim.o.laststatus = 3
vim.o.swapfile = false
vim.o.undofile = true
vim.o.shiftwidth = 0
vim.o.tabstop = 4
vim.o.expandtab = true
vim.o.scrolloff = 3
vim.o.splitright = true
vim.o.splitbelow = true
vim.opt.completeopt:append({ "menuone", "noselect" })
if vim.fn.executable("rg") == 1 then
   vim.o.grepprg = "rg --vimgrep --smart-case"
end

local map = vim.keymap.set

if vim.g.neovide then
   vim.o.guifont = "CommitMono:h13"
   vim.o.linespace = 12
   map("i", "<C-S-v>", '<C-o>"+p<C-o>==<C-o>$')
   map("v", "<C-S-c>", '"+Y')
end

map({ "n", "x" }, "<Space>", "<Nop>")
vim.g.mapleader = " "
vim.g.maplocalleader = ","

map("n", "<leader>pl", function() vim.pack.update(nil, { offline = true }) end)

-- Dealing with word wrap
map("n", "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })
map("n", "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })

-- Escape inside terminal buffers
map("t", "<Esc>", "<C-\\><C-n>")
map("t", "<C-v><Esc>", "<Esc>")

-- Move a block of lines in visual mode
map("x", "J", ":m '>+1<CR>gv=gv")
map("x", "K", ":m '<-2<CR>gv=gv")

map("n", "<leader>u", function()
   if vim.fn.exists(":Undotree") == 0 then
      vim.cmd("packadd nvim.undotree")
   end
   vim.cmd("Undotree")
end)

map("n", "<leader>/", ":grep ")
map("n", "<leader>b", ":b ")
map("n", "<leader>x", "<cmd>.lua<cr>")

-- Correct the last spelling error with the first suggestion
map("i", "<C-l>", "<C-g>u<Esc>[s1z=`]a<C-g>u")

-- Keep the cursor in the middle of the screen
map("n", "<C-d>", "<C-d>zz")
map("n", "<C-u>", "<C-u>zz")
map("n", "n", "nzzzv")
map("n", "N", "Nzzzv")

-- Paste and delete without overwriting what was copied, copy to the clipboard
map("x", "<leader>p", '"_dP')
map({ "n", "x" }, "<leader>d", '"_d')
map({ "n", "x" }, "<leader>y", '"+y')
map("n", "<leader>Y", '"+Y')
