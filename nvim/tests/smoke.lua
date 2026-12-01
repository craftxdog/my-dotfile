local function check()
  assert(not require("lazy.core.config").options.local_spec, "Project-local lazy specs must be disabled")
  assert(vim.treesitter.language.get_lang("mdx") == "markdown", "MDX parser mapping is missing")
  assert(vim.treesitter.language.get_lang("jsonc") == "json", "JSONC parser mapping is missing")
  assert(vim.filetype.match({ filename = "mail.mjml" }) == "html", "MJML filetype is missing")

  for _, lang in ipairs({ "astro", "json", "markdown", "prisma", "python", "rust", "sql", "svelte", "vue" }) do
    local ok, loaded = pcall(vim.treesitter.language.add, lang)
    assert(ok and loaded, "Tree-sitter parser unavailable: " .. lang)
  end

  local servers = LazyVim.opts("nvim-lspconfig").servers
  for _, name in ipairs({
    "astro",
    "prismals",
    "pyright",
    "ruff",
    "rust_analyzer",
    "sqruff",
    "svelte",
    "tombi",
    "vue_ls",
  }) do
    assert(servers[name] and servers[name].enabled ~= false, "Language server not configured: " .. name)
  end

  local directory = vim.fn.tempname()
  assert(vim.fn.mkdir(directory, "p") == 1, "Could not create temporary directory")
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_name(buf, directory .. "/example.sql")
  local root
  servers.sqruff.root_dir(buf, function(value)
    root = value
  end)
  assert(root == nil, "Sqruff must not start without a project configuration")
  vim.fn.writefile({ "[sqruff]", "dialect = postgres" }, directory .. "/.sqruff")
  servers.sqruff.root_dir(buf, function(value)
    root = value
  end)
  assert(
    root and vim.uv.fs_realpath(root) == vim.uv.fs_realpath(directory),
    "Sqruff did not find the project configuration"
  )
  vim.api.nvim_buf_delete(buf, { force = true })
  vim.fn.delete(directory, "rf")

  local lazygit = LazyVim.opts("snacks.nvim").lazygit
  assert(lazygit.win.width >= 0.95 and lazygit.win.height >= 0.95, "LazyGit window is too small")
  assert(lazygit.win.keys.term_normal == false, "LazyGit must receive Escape")
  assert(require("lazy.core.config").plugins["codediff.nvim"], "CodeDiff is missing")
end

local ok, err = xpcall(check, debug.traceback)
if not ok then
  io.stderr:write(err .. "\n")
  vim.cmd("cquit")
else
  print("Configuration smoke test passed")
  vim.cmd("qa!")
end
