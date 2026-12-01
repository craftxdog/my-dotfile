require("craftzdog.discipline").cowboy()

local keymap = vim.keymap
local opts = { noremap = true, silent = true }

keymap.set("i", "jj", "<Esc>", { desc = "Exit Insert Mode" })

-- Keep deletes and changes out of the default register.
keymap.set("n", "x", '"_x')
for _, mode in ipairs({ "n", "x" }) do
  keymap.set(mode, "<leader>p", '"0p')
  keymap.set(mode, "<leader>c", '"_c')
  keymap.set(mode, "<leader>C", '"_C')
  keymap.set(mode, "<leader>d", '"_d')
  keymap.set(mode, "<leader>D", '"_D')
end
keymap.set("n", "<leader>P", '"0P')

keymap.set("n", "+", "<C-a>", opts)
keymap.set("n", "-", "<C-x>", opts)
keymap.set("n", "dw", 'vb"_d', opts)
keymap.set("n", "<C-a>", "gg<S-v>G", opts)
keymap.set("n", "<leader>o", "o<Esc>^Da", opts)
keymap.set("n", "<leader>O", "O<Esc>^Da", opts)
keymap.set("n", "<C-m>", "<C-i>", opts)

-- The navigation grammar from craftzdog/dotfiles.
keymap.set("n", "te", ":tabedit", { desc = "New tab" })
keymap.set("n", "<Tab>", "<Cmd>BufferLineCycleNext<CR>", { silent = true, desc = "Next buffer" })
keymap.set("n", "<S-Tab>", "<Cmd>BufferLineCyclePrev<CR>", { silent = true, desc = "Previous buffer" })
keymap.set("n", "ss", "<Cmd>split<CR>", { silent = true, desc = "Split horizontally" })
keymap.set("n", "sv", "<Cmd>vsplit<CR>", { silent = true, desc = "Split vertically" })
keymap.set("n", "sh", "<C-w>h", { silent = true, desc = "Focus left panel" })
keymap.set("n", "sj", "<C-w>j", { silent = true, desc = "Focus lower panel" })
keymap.set("n", "sk", "<C-w>k", { silent = true, desc = "Focus upper panel" })
keymap.set("n", "sl", "<C-w>l", { silent = true, desc = "Focus right panel" })
keymap.set("n", "<C-w><Left>", "<C-w><", { silent = true, desc = "Narrow panel" })
keymap.set("n", "<C-w><Right>", "<C-w>>", { silent = true, desc = "Widen panel" })
keymap.set("n", "<C-w><Up>", "<C-w>+", { silent = true, desc = "Taller panel" })
keymap.set("n", "<C-w><Down>", "<C-w>-", { silent = true, desc = "Shorter panel" })

keymap.set("n", "<C-j>", vim.diagnostic.goto_next, { silent = true, desc = "Next diagnostic" })
keymap.set("n", "<leader>r", function()
  require("craftzdog.hsl").replace_hex_with_hsl()
end, { desc = "Convert hex color to HSL" })
keymap.set("n", "<leader>i", function()
  require("craftzdog.lsp").toggle_inlay_hints()
end, { desc = "Toggle inlay hints" })

local function copy_path_with_line(relative)
  local path = vim.api.nvim_buf_get_name(0)
  if path == "" then
    vim.notify("Buffer has no file name", vim.log.levels.WARN)
    return
  end
  if relative then
    path = vim.fn.fnamemodify(path, ":.")
  end
  path = path .. "#L" .. vim.api.nvim_win_get_cursor(0)[1]
  vim.fn.setreg("+", path)
  vim.notify("Copied " .. path)
end

keymap.set("n", "<leader>yf", function()
  copy_path_with_line(true)
end, { desc = "Copy relative path and line" })
keymap.set("n", "<leader>yp", function()
  copy_path_with_line(false)
end, { desc = "Copy absolute path and line" })

vim.api.nvim_create_user_command("ToggleAutoformat", function()
  require("craftzdog.lsp").toggle_autoformat()
end, { desc = "Toggle format on save" })
