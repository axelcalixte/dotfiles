vim.pack.add({
   "https://github.com/stevearc/oil.nvim",
   { src = "https://github.com/nvim-mini/mini.nvim", version = "stable" },
})

require("mini.icons").setup({})

-- Declare a global function to retrieve the current directory
function _G.get_oil_winbar()
  local bufnr = vim.api.nvim_win_get_buf(vim.g.statusline_winid)
  local dir = require("oil").get_current_dir(bufnr)
  if dir then
    return vim.fn.fnamemodify(dir, ":~")
  else
    -- If there is no current directory (e.g. over ssh), just show the buffer name
    return vim.api.nvim_buf_get_name(0)
  end
end

require("oil").setup({
   delete_to_trash = true,
   view_options = {
      show_hidden = true
   },
   win_options = {
      winbar = "%!v:lua.get_oil_winbar()"
   }
})

vim.keymap.set("n", "-", "<CMD>Oil<CR>", { desc = "Open parent directory" })

require("mini.files").setup({
   windows = { preview = true, width_preview = 50 }
})
vim.keymap.set("n", "<leader>e", function() MiniFiles.open() end)
