vim.g.mapleader = " "

local mason_bin = vim.fn.stdpath("data") .. "/mason/bin"
local path_separator = vim.fn.has("win32") == 1 and ";" or ":"
local path = vim.env.PATH or ""
if
  vim.fn.isdirectory(mason_bin) == 1
  and not vim.tbl_contains(vim.split(path, path_separator, { plain = true }), mason_bin)
then
  vim.env.PATH = mason_bin .. path_separator .. path
end

vim.opt.encoding = "utf-8"
vim.opt.fileencoding = "utf-8"
vim.opt.number = true
vim.opt.title = true
vim.opt.autoindent = true
vim.opt.smartindent = true
vim.opt.hlsearch = true
vim.opt.backup = false
vim.opt.showcmd = true
vim.opt.laststatus = 3
vim.opt.expandtab = true
vim.opt.scrolloff = 10
vim.opt.backupskip = { "/tmp/*", "/private/tmp/*" }
vim.opt.inccommand = "split"
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.smarttab = true
vim.opt.breakindent = true
vim.opt.shiftwidth = 2
vim.opt.tabstop = 2
vim.opt.wrap = false
vim.opt.backspace = { "start", "eol", "indent" }
vim.opt.path:append({ "**" })
vim.opt.wildignore:append({ "*/node_modules/*" })
vim.opt.splitbelow = true
vim.opt.splitright = true
vim.opt.splitkeep = "cursor"
vim.opt.mouse = ""
vim.opt.formatoptions:append({ "r" })

if vim.fn.has("nvim-0.8") == 1 then
  vim.opt.cmdheight = 0
end

vim.filetype.add({
  extension = { mdx = "mdx", mjml = "html" },
})
vim.treesitter.language.register("markdown", "mdx")
vim.treesitter.language.register("json", "jsonc")

-- The source configuration uses Telescope and Blink. Keep the TypeScript
-- client modern: vtsls follows each workspace's installed SDK.
vim.g.lazyvim_prettier_needs_config = true
vim.g.lazyvim_picker = "telescope"
vim.g.lazyvim_cmp = "blink.cmp"
vim.g.lazyvim_ts_lsp = "vtsls"
