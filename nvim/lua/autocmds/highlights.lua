local colors = {
  StatusLine = { fg = "#e6edf3", bg = "#21262d" },
  StatusLineNC = { fg = "#7d8590", bg = "#161b22" },
  FloatBorder = { link = "DiagnosticSignInfo" },
  FFFBorder = { fg = "#30363d", bg = "#0b0f14" },
  NoiceCmdlinePopup = { link = "NormalFloat" },
  NoiceCmdlinePopupBorder = { link = "FFFBorder" },
  NoiceCmdlinePopupBorderSearch = { link = "FFFBorder" },
  NoiceCmdlinePopupTitle = { link = "FloatTitle" },
  TabLineSel = {
    fg = "#e6edf3",
    bg = "#21262d",
    bold = true,
    underline = true,
    sp = "#30363d",
  },
  TabLine = { fg = "#7d8590", bg = "#0d1117", underline = true, sp = "#30363d" },
  TabLineFill = { bg = "#0d1117", underline = true, sp = "#30363d" },
  YankHighlight = { bg = "#264f78" },
}

local function apply()
  for group, hl in pairs(colors) do
    vim.api.nvim_set_hl(0, group, hl)
  end
end

vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("HighlightOverrides", { clear = true }),
  callback = apply,
})

apply()
