vim.pack.add({"https://github.com/ibhagwan/fzf-lua"})
vim.pack.add({"https://github.com/folke/snacks.nvim"})

local utils = require("utils")

local fzf = require("fzf-lua")
fzf.setup({ "ivy" })
local snacks = require("snacks")
snacks.setup({
   picker = {
      layout = {
         preset = "ivy_split"
      }
   }
})

local picker = snacks.picker
vim.keymap.set("n", "<leader><leader>", function() fzf.resume() end)
vim.keymap.set("n", "<leader>fb", function() fzf.buffers() end)
vim.keymap.set("n", "<leader>fg", function() fzf.live_grep() end)
vim.keymap.set("n", "<leader>fk", function() fzf.keymaps() end)
vim.keymap.set("n", "<leader>ff", function()
   if vim.fs.root(0, ".git") == nil then
      fzf.files()
   else
      fzf.git_files()
   end
end)
local function find_projects()
   local projects = {}
   local projects_dir = vim.fn.expand("~/Projects")
   
   local function scan_dir(dir, depth)
      if depth > 5 then return end
      
      -- Check if current directory is a project
      if vim.fn.filereadable(dir .. "/pom.xml") == 1 or vim.fn.filereadable(dir .. "/package.json") == 1 then
         table.insert(projects, dir)
         return -- Don't traverse deeper
      end
      
      -- Scan subdirectories
      local handle = vim.loop.fs_scandir(dir)
      if handle then
         while true do
            local name, type = vim.loop.fs_scandir_next(handle)
            if not name then break end
            if type == "directory" and not vim.startswith(name, ".") then
               scan_dir(dir .. "/" .. name, depth + 1)
            end
         end
      end
   end
   
   scan_dir(projects_dir, 0)
   return projects
end

vim.keymap.set("n", "<leader>cd", function()
   local projects = find_projects()
   
   if #projects == 0 then
      vim.notify("No projects found in ~/Projects", vim.log.levels.WARN)
      return
   end
   
   fzf.fzf_exec(projects, {
      prompt = "Projects> ",
      actions = {
         default = function(selected)
            if selected and selected[1] then
               local project_path = selected[1]
               
               -- Check if any tab already has this project as tcd
               local found_tab = nil
               for tab_id = 1, vim.fn.tabpagenr("$") do
                  local tab_cwd = vim.fn.getcmdwintype() == "" and vim.fn.getcwd(-1, tab_id) or nil
                  if tab_cwd and tab_cwd == project_path then
                     found_tab = tab_id
                     break
                  end
               end
               
               if found_tab then
                  -- Go to existing tab
                  vim.cmd("tabnext " .. found_tab)
                  vim.notify("Switched to existing tab for project: " .. project_path)
               else
                  -- Create new tab
                  vim.cmd("tabnew")
                  vim.cmd("tcd " .. project_path)
                  vim.notify("Changed to project: " .. project_path)
               end
            end
         end,
      },
   })
end)

vim.keymap.set("n", "gO", function() fzf.lsp_document_symbols() end)
vim.keymap.set("n", "grr", function() fzf.lsp_references() end)
vim.keymap.set("n", "<c-w>D", function() fzf.diagnostics_document() end)
