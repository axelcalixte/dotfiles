vim.pack.add({
   "https://github.com/neovim/nvim-lspconfig",
})

local function latest_lombok_jar()
  local jars = vim.fn.glob(
    "~/.m2/repository/org/projectlombok/lombok/*/lombok-*.jar",
    false,
    true
  )
  if #jars == 0 then
    return nil
  end
  table.sort(jars, function(a, b)
    local version = function(p)
      return vim.fn.fnamemodify(vim.fn.fnamemodify(p, ":h"), ":t")
    end
    local va, vb = vim.version.parse(version(a)), vim.version.parse(version(b))
    if va and vb then
      return va > vb
    end
    return version(a) > version(b)
  end)
  return jars[1]
end

local lombok = latest_lombok_jar()
if lombok then
  local existing = os.getenv("JDTLS_JVM_ARGS")
  vim.env.JDTLS_JVM_ARGS = (existing and existing .. " " or "") .. "-javaagent:" .. lombok
end

vim.lsp.enable("jdtls")
