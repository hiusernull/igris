local map = vim.keymap.set

map("n", "<Esc>", "<cmd>nohlsearch<cr>")
map("n", "<leader>w", "<cmd>write<cr>", { desc = "Write" })
map("n", "<leader>q", "<cmd>quit<cr>", { desc = "Quit" })
map("n", "<leader>e", "<cmd>Explore<cr>", { desc = "Explore" })
map("n", "<leader>f", ":find ", { desc = "Find file" })
map("n", "<leader>g", ":grep ", { desc = "Grep" })
map("n", "<leader>b", ":buffer ", { desc = "Buffer" })
map("n", "<C-h>", "<C-w>h")
map("n", "<C-j>", "<C-w>j")
map("n", "<C-k>", "<C-w>k")
map("n", "<C-l>", "<C-w>l")
map("n", "<S-h>", "<cmd>bprevious<cr>")
map("n", "<S-l>", "<cmd>bnext<cr>")
map("v", "<", "<gv")
map("v", ">", ">gv")
map("v", "J", ":move '>+1<cr>gv=gv")
map("v", "K", ":move '<-2<cr>gv=gv")
map("n", "<leader>d", vim.diagnostic.open_float, { desc = "Diagnostic" })

vim.opt.path:append("**")
vim.opt.wildignore:append({ "*/target/*", "*/node_modules/*", "*/.git/*" })
if vim.fn.executable("rg") == 1 then
  vim.opt.grepprg = "rg --vimgrep --smart-case"
end
