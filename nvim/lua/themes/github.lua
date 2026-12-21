require("github-theme").setup({
  specs = {
    github_dark_tritanopia = {
      bg1 = "#090c10",
    },
  },
})

local groups = {
  StatusLine = { fg = "#e6edf3", bg = "#21262d" },
  StatusLineNC = { fg = "#7d8590", bg = "#161b22" },
  StatusModeNormal = { fg = "#ffffff", bg = "#1f6feb", bold = true },
  StatusModeInsert = { fg = "#ffffff", bg = "#3d7c47", bold = true },
  StatusModeVisual = { fg = "#ffffff", bg = "#8957e5", bold = true },
  StatusModeSelect = { fg = "#ffffff", bg = "#bd561d", bold = true },
  StatusModeReplace = { fg = "#ffffff", bg = "#da3633", bold = true },
  StatusModeCommand = { fg = "#ffffff", bg = "#9e6a03", bold = true },
  StatusModeTerminal = { fg = "#ffffff", bg = "#bf4b8a", bold = true },
  StatusRecording = { fg = "#ffffff", bg = "#da3633", bold = true },
  StatusBlock = { fg = "#e6edf3", bg = "#30363d" },
  StatusEncoding = { fg = "#e6edf3", bg = "#0d1117" },
  StatusMuted = { fg = "#7d8590" },
  StatusKeys = { fg = "#e6edf3", bold = true },

  TabLineSel = {
    fg = "#e6edf3",
    bg = "#21262d",
    bold = true,
    underline = true,
    sp = "#30363d",
  },

  TabLine = { fg = "#7d8590", bg = "#0d1117", underline = true, sp = "#30363d" },
  TabLineFill = { bg = "#0d1117", underline = true, sp = "#30363d" },
  YankHighlight = { bg = "#A7C7E7", fg = "#000000" },
}

vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("GithubThemeOverrides", { clear = true }),
  pattern = "github_dark*",
  callback = function()
    for group, hl in pairs(groups) do
      vim.api.nvim_set_hl(0, group, hl)
    end
  end,
})
