local group = vim.api.nvim_create_augroup("editing", {})
local autocmd = vim.api.nvim_create_autocmd

autocmd("TextYankPost", {
   desc = "Highlight copied text",
   group = group,
   callback = function() vim.hl.on_yank() end,
})

autocmd("BufEnter", {
   desc = "Do not continue comments on new lines, filetypes set this for each buffer",
   group = group,
   callback = function() vim.opt_local.formatoptions:remove({ "c", "r", "o" }) end,
})

autocmd("BufWritePre", {
   desc = "Remove spaces at the end of lines",
   group = group,
   callback = function()
      local view = vim.fn.winsaveview()
      vim.cmd([[keeppatterns %s/\s\+$//e]])
      vim.fn.winrestview(view)
   end,
})

autocmd("QuickFixCmdPost", {
   desc = "Add :Cfilter once there is a quickfix list",
   group = group,
   callback = function() vim.cmd.packadd("cfilter") end,
})
