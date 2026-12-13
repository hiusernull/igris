local modes = {
  n = "NORMAL",
  i = "INSERT",
  v = "VISUAL",
  V = "V-LINE",
  ["\22"] = "V-BLOCK",
  c = "COMMAND",
  R = "REPLACE",
  t = "TERMINAL",
  s = "SELECT",
}

function IgrisLine()
  local mode = modes[vim.api.nvim_get_mode().mode:sub(1, 1)] or "NORMAL"
  local counts = vim.diagnostic.count(0)
  local errors = counts[vim.diagnostic.severity.ERROR] or 0
  local warns = counts[vim.diagnostic.severity.WARN] or 0
  local diag = (errors + warns > 0) and string.format(" E%d W%d ", errors, warns) or ""
  return table.concat({
    "%#LineMode# ", mode, " ",
    "%#LineFile# %f%m%r ",
    "%#LineMuted#", diag,
    "%=",
    "%#LineMuted# %{&filetype} ",
    "%#LineFile# %l:%c ",
    "%#LineMode# %p%% ",
  })
end

vim.o.statusline = "%!v:lua.IgrisLine()"
