local group = vim.api.nvim_create_augroup("igris", { clear = true })
local autocmd = function(event, opts)
  opts.group = group
  vim.api.nvim_create_autocmd(event, opts)
end

autocmd("FileType", {
  callback = function(event)
    pcall(vim.treesitter.start, event.buf)
  end,
})

autocmd("BufReadPost", {
  callback = function(event)
    local mark = vim.api.nvim_buf_get_mark(event.buf, '"')
    local lines = vim.api.nvim_buf_line_count(event.buf)
    if mark[1] > 0 and mark[1] <= lines and vim.bo[event.buf].filetype ~= "gitcommit" then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

autocmd("VimResized", {
  command = "wincmd =",
})

autocmd({ "FocusGained", "BufEnter" }, {
  command = "silent! checktime",
})

autocmd("FileType", {
  pattern = { "help", "qf", "checkhealth" },
  callback = function(event)
    vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = event.buf })
  end,
})

if vim.fn.executable("rg") == 1 then
  local files
  autocmd("CmdlineEnter", {
    pattern = ":",
    callback = function()
      files = nil
    end,
  })
  function _G.IgrisFind(arg)
    files = files or vim.fn.systemlist("rg --files --hidden --glob '!.git'")
    if arg == "" then
      return files
    end
    return vim.fn.matchfuzzy(files, arg)
  end
  vim.o.findfunc = "v:lua.IgrisFind"
end
