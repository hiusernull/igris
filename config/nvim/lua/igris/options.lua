local o = vim.opt

vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.g.netrw_banner = 0
vim.g.netrw_liststyle = 3
vim.g.netrw_winsize = 25

o.number = true
o.relativenumber = true
o.signcolumn = "yes"
o.cursorline = true
o.termguicolors = true
o.mouse = "a"
o.clipboard = "unnamedplus"
o.undofile = true
o.swapfile = false
o.updatetime = 300
o.timeoutlen = 400
o.splitright = true
o.splitbelow = true
o.ignorecase = true
o.smartcase = true
o.expandtab = true
o.shiftwidth = 4
o.tabstop = 4
o.smartindent = true
o.wrap = false
o.scrolloff = 6
o.sidescrolloff = 8
o.showmode = false
o.laststatus = 3
o.pumheight = 12
o.completeopt = { "menuone", "noselect", "popup", "fuzzy" }
o.fillchars = { eob = " ", vert = "│" }
o.list = true
o.listchars = { tab = "  ", trail = "·", nbsp = "␣" }
o.winborder = "rounded"

vim.api.nvim_create_autocmd("TextYankPost", {
  callback = function()
    vim.hl.on_yank({ timeout = 150 })
  end,
})
