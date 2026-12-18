-- Port of Zed's "GitHub Dark Default" theme (github-dark-default extension)
-- plus the overrides in zed/settings.json.
--
-- Zed resolves a syntax capture by its longest matching prefix in the theme
-- (`function.method` -> `function`), and anything unmatched renders as plain
-- text. Every `@capture` group below is resolved the same way. Values the
-- theme leaves unset use Zed's built-in dark defaults (Radix scales).

vim.cmd("highlight clear")
vim.o.background = "dark"
vim.g.colors_name = "zed"

local p = {
  bg = "#0d1117",
  surface = "#010409", -- panels, tab bar
  elevated = "#0b0f14", -- popovers, floats
  tab_active = "#21262d",
  border = "#30363d",
  border_focused = "#1f6feb",
  text = "#e6edf3",
  muted = "#7d8590",
  line_nr = "#6e7681",
  -- syntax
  comment = "#8b949e",
  keyword = "#ff7b72",
  string = "#a5d6ff",
  constant = "#79c0ff",
  func = "#d2a8ff",
  green = "#7ee787",
  orange = "#ffa657",
  -- status
  created = "#56d364",
  modified = "#58a6ff",
  deleted = "#f85149",
  conflict = "#db6d28",
  error = "#e5484d", -- Zed default: red 9
  warning = "#fbe557",
  info = "#0090ff", -- Zed default: blue 9
  hint = "#7d8590",
  -- Zed defaults for unset UI colors
  selection = "#0d2847", -- player selection: blue 3
  search = "#31312e", -- search.match_background: sand 5
  search_active = "#222221", -- search.active_match_background: sand 3
}

-- Flattens a Zed `#rrggbbaa` color over the editor background.
local function blend(hex, alpha, base)
  base = base or p.bg
  local function channel(color, i)
    return tonumber(color:sub(i, i + 1), 16)
  end
  local out = "#"
  for _, i in ipairs({ 2, 4, 6 }) do
    local c = channel(hex, i) * alpha + channel(base, i) * (1 - alpha)
    out = out .. string.format("%02x", math.floor(c + 0.5))
  end
  return out
end

local hover = blend("#6e7681", 0x1a / 255) -- ghost_element.hover, active line
local selected = blend("#6e7681", 0x66 / 255) -- element.selected

-- Zed syntax tokens -> nvim capture prefixes. Unlisted captures = plain text.
local captures = {
  ["@comment"] = { fg = p.comment },
  ["@keyword"] = { fg = p.keyword },
  ["@string"] = { fg = p.string },
  ["@string.escape"] = { fg = p.keyword },
  ["@character"] = { fg = p.string },
  ["@number"] = { fg = p.constant },
  ["@boolean"] = { fg = p.constant },
  ["@constant"] = { fg = p.constant },
  ["@type"] = { fg = p.constant },
  ["@function"] = { fg = p.func },
  ["@constructor"] = { fg = p.green },
  ["@variable"] = { fg = p.text },
  ["@variable.builtin"] = { fg = p.constant }, -- variable.special
  ["@label"] = { fg = p.orange },
  ["@tag"] = { fg = p.green },
  ["@tag.attribute"] = { fg = p.text },
  ["@tag.delimiter"] = { fg = p.text },
  ["@markup.heading"] = { fg = p.orange }, -- title
  ["@markup.strong"] = { fg = p.text, bold = true },
  ["@markup.italic"] = { fg = p.text, italic = true },
  ["@markup.strikethrough"] = { strikethrough = true },
  ["@markup.underline"] = { underline = true },
  ["@markup.link"] = { fg = p.string },
  ["@markup.raw"] = { fg = p.string }, -- text.literal
  ["@diff.plus"] = { fg = p.created },
  ["@diff.minus"] = { fg = p.deleted },
  ["@diff.delta"] = { fg = p.modified },
}

-- Groups that must stay attribute-free: they are layered on top of others.
local passthrough = {
  ["@spell"] = true,
  ["@nospell"] = true,
  ["@conceal"] = true,
  ["@none"] = true,
}

local function resolve(group)
  local name = group
  while name do
    if captures[name] then
      return captures[name]
    end
    name = name:match("^(.+)%.[^.]+$")
  end
  return { fg = p.text }
end

local groups = {
  -- Editor
  Normal = { fg = p.text, bg = "#000000" },
  NormalNC = { fg = p.text, bg = "#000000" },
  NormalFloat = { fg = p.text, bg = p.elevated },
  FloatBorder = { fg = p.border, bg = p.elevated },
  FloatTitle = { fg = p.text, bg = p.elevated, bold = true },
  Cursor = { fg = p.bg, bg = "#ffffff" },
  CursorLine = { bg = hover },
  CursorColumn = { bg = hover },
  ColorColumn = { bg = p.border }, -- wrap_guide
  LineNr = { fg = p.line_nr },
  CursorLineNr = { fg = p.text },
  SignColumn = {},
  FoldColumn = { fg = p.line_nr },
  Folded = { fg = p.muted, bg = "#161b22" },
  EndOfBuffer = { fg = p.bg },
  NonText = { fg = "#484f58" },
  Whitespace = { fg = "#484f58" },
  SpecialKey = { fg = "#484f58" },
  Conceal = { fg = p.muted },
  Visual = { bg = p.selection },
  VisualNOS = { bg = p.selection },
  Search = { bg = p.search },
  CurSearch = { bg = p.search_active },
  IncSearch = { bg = p.search_active },
  Substitute = { bg = p.search },
  MatchParen = { bg = selected },
  WinSeparator = { fg = p.border },
  VertSplit = { fg = p.border },
  Directory = { fg = p.text },
  Title = { fg = p.orange },
  StatusLine = { fg = p.text, bg = p.bg },
  StatusLineNC = { fg = p.muted, bg = p.bg },
  TabLine = { fg = p.muted, bg = p.surface },
  TabLineFill = { bg = p.surface },
  TabLineSel = { fg = p.text, bg = p.tab_active },
  WinBar = { fg = p.text },
  WinBarNC = { fg = p.muted },
  StatusModeNormal = { fg = "#ffffff", bg = "#1f6feb", bold = true },
  StatusModeInsert = { fg = "#ffffff", bg = "#3d7c47", bold = true },
  StatusModeVisual = { fg = "#ffffff", bg = "#8957e5", bold = true },
  StatusModeSelect = { fg = "#ffffff", bg = "#bd561d", bold = true },
  StatusModeReplace = { fg = "#ffffff", bg = "#da3633", bold = true },
  StatusModeCommand = { fg = "#ffffff", bg = "#9e6a03", bold = true },
  StatusModeTerminal = { fg = "#ffffff", bg = "#bf4b8a", bold = true },
  StatusBlock = { fg = p.text, bg = p.border },
  StatusEncoding = { fg = p.text, bg = p.bg },
  StatusMuted = { fg = p.muted },
  StatusRecording = { fg = "#ffffff", bg = "#da3633", bold = true },
  StatusKeys = { fg = p.text, bold = true },
  Pmenu = { fg = p.text, bg = p.elevated },
  PmenuSel = { bg = selected },
  PmenuSbar = { bg = p.elevated },
  PmenuThumb = { bg = blend("#8b949e", 0x33 / 255, p.elevated) },
  PmenuMatch = { fg = p.modified, bold = true },
  PmenuMatchSel = { fg = p.modified, bold = true },
  WildMenu = { bg = selected },
  QuickFixLine = { bg = selected },
  ModeMsg = { fg = p.text },
  MoreMsg = { fg = p.modified },
  Question = { fg = p.modified },
  ErrorMsg = { fg = p.error },
  WarningMsg = { fg = p.warning },
  SpellBad = { undercurl = true, sp = p.error },
  SpellCap = { undercurl = true, sp = p.warning },
  SpellLocal = { undercurl = true, sp = p.info },
  SpellRare = { undercurl = true, sp = p.hint },

  -- Legacy syntax (non-treesitter buffers, and plugins that link to these)
  Comment = { fg = p.comment },
  Constant = { fg = p.constant },
  String = { fg = p.string },
  Character = { fg = p.string },
  Number = { fg = p.constant },
  Boolean = { fg = p.constant },
  Float = { fg = p.constant },
  Identifier = { fg = p.text },
  Function = { fg = p.func },
  Statement = { fg = p.keyword },
  Conditional = { fg = p.keyword },
  Repeat = { fg = p.keyword },
  Label = { fg = p.orange },
  Operator = { fg = p.text },
  Keyword = { fg = p.keyword },
  Exception = { fg = p.keyword },
  PreProc = { fg = p.keyword },
  Include = { fg = p.keyword },
  Define = { fg = p.keyword },
  Macro = { fg = p.func },
  PreCondit = { fg = p.keyword },
  Type = { fg = p.constant },
  StorageClass = { fg = p.keyword },
  Structure = { fg = p.constant },
  Typedef = { fg = p.constant },
  Special = { fg = p.constant },
  SpecialChar = { fg = p.keyword },
  Tag = { fg = p.green },
  Delimiter = { fg = p.text },
  SpecialComment = { fg = p.comment },
  Debug = { fg = p.orange },
  Underlined = { underline = true },
  Error = { fg = p.error },
  Todo = { fg = p.comment, bold = true },
  Added = { fg = p.created },
  Changed = { fg = p.modified },
  Removed = { fg = p.deleted },

  -- Diff
  DiffAdd = { bg = blend(p.created, 0.15) },
  DiffChange = { bg = blend(p.modified, 0.1) },
  DiffDelete = { fg = blend(p.deleted, 0.5), bg = blend(p.deleted, 0.15) },
  DiffText = { bg = blend(p.modified, 0.3) },

  -- Diagnostics
  DiagnosticError = { fg = p.error },
  DiagnosticWarn = { fg = p.warning },
  DiagnosticInfo = { fg = p.info },
  DiagnosticHint = { fg = p.hint },
  DiagnosticOk = { fg = p.created },
  DiagnosticUnderlineError = { undercurl = true, sp = p.error },
  DiagnosticUnderlineWarn = { undercurl = true, sp = p.warning },
  DiagnosticUnderlineInfo = { undercurl = true, sp = p.info },
  DiagnosticUnderlineHint = { undercurl = true, sp = p.hint },
  DiagnosticUnnecessary = { fg = p.line_nr },
  DiagnosticDeprecated = { strikethrough = true },

  -- LSP
  LspReferenceText = { bg = hover }, -- document_highlight.read_background
  LspReferenceRead = { bg = hover },
  LspReferenceWrite = { bg = hover },
  LspInlayHint = { fg = p.hint },
  LspCodeLens = { fg = p.muted },
  LspSignatureActiveParameter = { fg = p.text, bold = true },

  -- snacks explorer (Zed project panel)
  SnacksWinSeparator = { fg = p.border },
  SnacksPickerList = { fg = p.text, bg = p.surface },
  SnacksPickerListCursorLine = { bg = selected },
  SnacksExplorerRoot = { fg = p.text, bold = true },
  SnacksExplorerRootIcon = { fg = p.orange },
  SnacksExplorerRootIconDir = { fg = p.modified },
  SnacksExplorerChevron = { fg = p.muted },
  SnacksPickerTree = { fg = p.border },
  SnacksPickerFile = { fg = p.text },
  SnacksPickerDirectory = { fg = p.text },
  SnacksPickerPathHidden = { fg = p.text },
  SnacksPickerPathIgnored = { fg = p.line_nr },
  SnacksPickerGitStatusModified = { fg = p.modified },
  SnacksPickerGitStatusStaged = { fg = p.modified },
  SnacksPickerGitStatusRenamed = { fg = p.modified },
  SnacksPickerGitStatusAdded = { fg = p.created },
  SnacksPickerGitStatusUntracked = { fg = p.created },
  SnacksPickerGitStatusDeleted = { fg = p.deleted },
  SnacksPickerGitStatusUnmerged = { fg = p.conflict },
  SnacksPickerGitStatusIgnored = { fg = p.line_nr },

  AerialPanel = { fg = p.text, bg = p.surface },
  AerialCursorLine = { bg = selected },
  AerialWinSeparator = { fg = p.border },
  AerialNormal = { fg = p.text },
  AerialNormalFloat = { fg = p.text },
  AerialLine = { bg = hover, bold = true },
  AerialLineNC = { bg = hover },
  AerialGuide = { fg = p.border },
  AerialPrivate = { fg = p.muted, italic = true },
  AerialProtected = { fg = p.muted },
  AerialFunctionIcon = { fg = p.func },
  AerialMethodIcon = { fg = p.func },
  AerialConstructorIcon = { fg = p.green },
  AerialClassIcon = { fg = p.orange },
  AerialStructIcon = { fg = p.orange },
  AerialInterfaceIcon = { fg = p.orange },
  AerialEnumIcon = { fg = p.orange },
  AerialTypeParameterIcon = { fg = p.orange },
  AerialModuleIcon = { fg = p.keyword },
  AerialNamespaceIcon = { fg = p.keyword },
  AerialPackageIcon = { fg = p.keyword },
  AerialConstantIcon = { fg = p.constant },
  AerialEnumMemberIcon = { fg = p.constant },
  AerialNumberIcon = { fg = p.constant },
  AerialBooleanIcon = { fg = p.constant },
  AerialFieldIcon = { fg = p.string },
  AerialPropertyIcon = { fg = p.string },
  AerialKeyIcon = { fg = p.string },
  AerialObjectIcon = { fg = p.string },
  AerialArrayIcon = { fg = p.string },
  AerialVariableIcon = { fg = p.text },
  AerialStringIcon = { fg = p.string },
  AerialCollapsedIcon = { fg = p.muted },

  -- gitsigns
  GitSignsAdd = { fg = p.created },
  GitSignsChange = { fg = p.modified },
  GitSignsDelete = { fg = p.deleted },
}

-- Treesitter captures (incl. the ones nvim links to legacy groups by default)
for _, group in ipairs(vim.fn.getcompletion("@", "highlight")) do
  if group:sub(1, 5) == "@lsp." then
    -- Zed has semantic tokens off by default: let treesitter decide.
    vim.api.nvim_set_hl(0, group, {})
  elseif passthrough[group] then
    vim.api.nvim_set_hl(0, group, {})
  else
    vim.api.nvim_set_hl(0, group, resolve(group))
  end
end
for group in pairs(captures) do
  vim.api.nvim_set_hl(0, group, captures[group])
end

for group, hl in pairs(groups) do
  vim.api.nvim_set_hl(0, group, hl)
end

-- Zed terminal ANSI colors
for i, color in ipairs({
  "#484f58",
  "#ff7b72",
  "#3fb950",
  "#d29922",
  "#58a6ff",
  "#bc8cff",
  "#39c5cf",
  "#b1bac4",
  "#6e7681",
  "#ffa198",
  "#56d364",
  "#e3b341",
  "#79c0ff",
  "#d2a8ff",
  "#56d4dd",
  "#ffffff",
}) do
  vim.g["terminal_color_" .. (i - 1)] = color
end
