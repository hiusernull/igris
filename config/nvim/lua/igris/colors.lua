local M = {}

local state = (vim.env.XDG_STATE_HOME or (vim.env.HOME .. "/.local/state")) .. "/igris/generated/nvim.lua"

local fallback = {
  mode = "dark",
  bg = "#111318",
  bgDim = "#0c0e13",
  bgLow = "#191c20",
  bgMid = "#1d2024",
  bgHigh = "#282a2f",
  bgTop = "#33353a",
  fg = "#e2e2e9",
  fgDim = "#c4c6d0",
  line = "#44474f",
  muted = "#8e9099",
  primary = "#a8c7fa",
  primaryBox = "#284777",
  onPrimaryBox = "#d6e3ff",
  secondary = "#bec6dc",
  tertiary = "#ddbce0",
  error = "#ffb4ab",
  red = "#f28b82",
  green = "#81c995",
  yellow = "#fdd663",
  blue = "#8ab4f8",
  magenta = "#d7aefb",
  cyan = "#78d9ec",
}

local function palette()
  local ok, value = pcall(dofile, state)
  if ok and type(value) == "table" then
    return value
  end
  return fallback
end

function M.load()
  local c = palette()
  vim.cmd("highlight clear")
  vim.o.background = c.mode
  vim.g.colors_name = "igris"

  local groups = {
    Normal = { fg = c.fg, bg = c.bg },
    NormalFloat = { fg = c.fg, bg = c.bgMid },
    FloatBorder = { fg = c.line, bg = c.bgMid },
    FloatTitle = { fg = c.primary, bg = c.bgMid, bold = true },
    Cursor = { fg = c.bg, bg = c.primary },
    CursorLine = { bg = c.bgLow },
    CursorLineNr = { fg = c.primary, bold = true },
    LineNr = { fg = c.line },
    SignColumn = { bg = c.bg },
    ColorColumn = { bg = c.bgLow },
    WinSeparator = { fg = c.bgHigh },
    StatusLine = { fg = c.fg, bg = c.bgMid },
    StatusLineNC = { fg = c.muted, bg = c.bgLow },
    TabLine = { fg = c.muted, bg = c.bgLow },
    TabLineSel = { fg = c.fg, bg = c.bgHigh },
    TabLineFill = { bg = c.bgDim },
    Visual = { bg = c.primaryBox },
    Search = { fg = c.onPrimaryBox, bg = c.primaryBox },
    IncSearch = { fg = c.bg, bg = c.primary },
    CurSearch = { link = "IncSearch" },
    MatchParen = { fg = c.primary, bold = true, underline = true },
    Pmenu = { fg = c.fg, bg = c.bgMid },
    PmenuSel = { fg = c.onPrimaryBox, bg = c.primaryBox },
    PmenuSbar = { bg = c.bgHigh },
    PmenuThumb = { bg = c.muted },
    NonText = { fg = c.line },
    Whitespace = { fg = c.line },
    Folded = { fg = c.fgDim, bg = c.bgLow },
    Directory = { fg = c.primary },
    Title = { fg = c.primary, bold = true },
    ErrorMsg = { fg = c.error },
    WarningMsg = { fg = c.yellow },
    ModeMsg = { fg = c.fgDim },
    MoreMsg = { fg = c.green },
    Question = { fg = c.blue },

    Comment = { fg = c.muted, italic = true },
    Constant = { fg = c.tertiary },
    String = { fg = c.green },
    Character = { fg = c.green },
    Number = { fg = c.tertiary },
    Boolean = { fg = c.tertiary },
    Identifier = { fg = c.fg },
    Function = { fg = c.primary },
    Statement = { fg = c.magenta },
    Keyword = { fg = c.magenta },
    Operator = { fg = c.fgDim },
    PreProc = { fg = c.cyan },
    Type = { fg = c.yellow },
    Special = { fg = c.cyan },
    Delimiter = { fg = c.fgDim },
    Todo = { fg = c.bg, bg = c.yellow, bold = true },
    Error = { fg = c.error },
    Underlined = { underline = true },

    ["@variable"] = { fg = c.fg },
    ["@variable.builtin"] = { fg = c.red },
    ["@variable.member"] = { fg = c.secondary },
    ["@property"] = { fg = c.secondary },
    ["@function.builtin"] = { fg = c.cyan },
    ["@constructor"] = { fg = c.yellow },
    ["@module"] = { fg = c.blue },
    ["@punctuation"] = { fg = c.fgDim },
    ["@tag"] = { fg = c.magenta },
    ["@tag.attribute"] = { fg = c.secondary },

    DiagnosticError = { fg = c.error },
    DiagnosticWarn = { fg = c.yellow },
    DiagnosticInfo = { fg = c.blue },
    DiagnosticHint = { fg = c.cyan },
    DiagnosticUnderlineError = { undercurl = true, sp = c.error },
    DiagnosticUnderlineWarn = { undercurl = true, sp = c.yellow },
    DiffAdd = { fg = c.green },
    DiffChange = { fg = c.yellow },
    DiffDelete = { fg = c.red },
    Added = { fg = c.green },
    Changed = { fg = c.yellow },
    Removed = { fg = c.red },

    LineMode = { fg = c.bg, bg = c.primary, bold = true },
    LineFile = { fg = c.fg, bg = c.bgHigh },
    LineMuted = { fg = c.fgDim, bg = c.bgMid },
  }

  for name, spec in pairs(groups) do
    vim.api.nvim_set_hl(0, name, spec)
  end
end

vim.api.nvim_create_autocmd("Signal", {
  pattern = "SIGUSR1",
  callback = function()
    M.load()
    vim.cmd("redraw!")
  end,
})

return M
