local active = {}

local function text(value, name)
  local parts = { name .. ":", value.title }
  if value.percentage then
    table.insert(parts, value.percentage .. "%")
  end
  if value.message then
    local message = value.message:gsub(":.*$", "")
    table.insert(parts, message)
  end
  return table.concat(parts, " ")
end

function LspProgressStatus()
  local latest
  for _, entry in pairs(active) do
    if not latest or entry.at > latest.at then
      latest = entry
    end
  end
  return latest and (latest.text .. "  ") or ""
end

vim.api.nvim_create_autocmd("LspProgress", {
  group = vim.api.nvim_create_augroup("LspProgressStatus", { clear = true }),
  callback = function(ev)
    local value = ev.data.params.value
    if type(value) ~= "table" then
      return
    end

    local key = ev.data.client_id .. "." .. tostring(ev.data.params.token)

    if value.kind == "end" then
      active[key] = nil
    else
      local client = vim.lsp.get_client_by_id(ev.data.client_id)
      local previous = active[key]
      if value.kind == "report" and previous then
        value.title = value.title or previous.title
      end
      active[key] = {
        title = value.title,
        text = text(value, client and client.name or "lsp"),
        at = vim.uv.hrtime(),
      }
    end

    vim.cmd.redrawstatus()
  end,
})

local modes = {
  n = { "NORMAL", "StatusModeNormal" },
  i = { "INSERT", "StatusModeInsert" },
  v = { "VISUAL", "StatusModeVisual" },
  V = { "V-LINE", "StatusModeVisual" },
  ["\22"] = { "V-BLOCK", "StatusModeVisual" },
  s = { "SELECT", "StatusModeSelect" },
  S = { "S-LINE", "StatusModeSelect" },
  ["\19"] = { "S-BLOCK", "StatusModeSelect" },
  R = { "REPLACE", "StatusModeReplace" },
  c = { "COMMAND", "StatusModeCommand" },
  t = { "TERMINAL", "StatusModeTerminal" },
  r = { "PROMPT", "StatusModeTerminal" },
  ["!"] = { "SHELL", "StatusModeTerminal" },
}

local defined = {}

local function define(name, hl)
  if not defined[name] then
    vim.api.nvim_set_hl(0, name, hl)
    defined[name] = true
  end
  return "%#" .. name .. "#"
end

local function fg_of(group)
  return vim.api.nvim_get_hl(0, { name = group, link = false }).fg
end

local function on_statusline(name, fg)
  local bg = vim.api.nvim_get_hl(0, { name = "StatusLine", link = false }).bg
  return define(name, { fg = fg, bg = bg })
end

local function current_mode()
  local mode = vim.api.nvim_get_mode().mode
  local entry = modes[mode:sub(1, 1)] or modes.n
  if mode:sub(1, 2) == "no" then
    entry = { "O-PENDING", modes.n[2] }
  end
  return entry[1], "%#" .. entry[2] .. "#"
end

function StatuslineMode()
  local label, hl = current_mode()
  return hl .. " " .. label .. " %*"
end

function StatuslineRecording()
  local reg = vim.fn.reg_recording()
  if reg == "" then
    return ""
  end
  return "%#StatusRecording# \u{f444} REC @" .. reg .. " %*"
end

function StatuslineKeys()
  return on_statusline("StatusKeysLine", fg_of("StatusKeys")) .. "%-8S%*  "
end

function StatuslineBranch()
  local head = vim.b.gitsigns_head
  if head == nil or head == "" then
    head = vim.g.gitsigns_head
  end
  if head == nil or head == "" then
    return " "
  end
  return "%#StatusBlock# \u{e725} " .. head .. " %* "
end

function StatuslineIcon()
  local ok, icons = pcall(require, "mini.icons")
  local filetype = vim.bo.filetype
  if not ok or filetype == "" then
    return ""
  end

  local glyph, group = icons.get("filetype", filetype)
  return on_statusline("StatusIcon" .. group, fg_of(group)) .. glyph .. "%* "
end

local severities = {
  { vim.diagnostic.severity.ERROR, "Error" },
  { vim.diagnostic.severity.WARN, "Warn" },
  { vim.diagnostic.severity.INFO, "Info" },
  { vim.diagnostic.severity.HINT, "Hint" },
}

function StatuslineDiagnostics()
  local counts = vim.diagnostic.count(0)
  local signs = (vim.diagnostic.config().signs or {}).text or {}
  local parts = {}
  for _, severity in ipairs(severities) do
    local count = counts[severity[1]]
    if count and count > 0 then
      table.insert(
        parts,
        on_statusline(
          "StatusDiag" .. severity[2],
          fg_of("Diagnostic" .. severity[2])
        )
          .. (signs[severity[1]] or severity[2]:sub(1, 1))
          .. " "
          .. count
      )
    end
  end
  if #parts == 0 then
    return ""
  end
  return table.concat(parts, " ") .. "%*  "
end

function StatuslineLsp()
  local names = {}
  for _, client in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do
    table.insert(names, client.name)
  end
  if #names == 0 then
    return ""
  end
  return on_statusline("StatusMutedLine", fg_of("StatusMuted"))
    .. "\u{f085} "
    .. table.concat(names, ", ")
    .. "%*  "
end

function StatuslinePosition()
  local _, hl = current_mode()
  return on_statusline("StatusMutedLine", fg_of("StatusMuted"))
    .. "%P %*"
    .. hl
    .. " %l:%c %*"
end

function StatuslineEncoding()
  local encoding = vim.bo.fileencoding ~= "" and vim.bo.fileencoding
    or vim.o.encoding
  return "%#StatusEncoding# " .. encoding .. "[" .. vim.bo.fileformat .. "] %*"
end

vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("StatuslineHighlights", { clear = true }),
  callback = function()
    defined = {}
  end,
})

vim.api.nvim_create_autocmd("User", {
  pattern = "GitSignsUpdate",
  group = vim.api.nvim_create_augroup("StatuslineBranch", { clear = true }),
  command = "redrawstatus",
})

vim.api.nvim_create_autocmd({ "RecordingEnter", "RecordingLeave" }, {
  group = vim.api.nvim_create_augroup("StatuslineRecording", { clear = true }),
  callback = function()
    vim.schedule(function()
      vim.cmd.redrawstatus()
    end)
  end,
})

vim.api.nvim_create_autocmd({
  "ModeChanged",
  "DiagnosticChanged",
  "LspAttach",
  "LspDetach",
}, {
  group = vim.api.nvim_create_augroup("StatuslineRedraw", { clear = true }),
  callback = function()
    vim.cmd.redrawstatus()
  end,
})

vim.o.statusline = table.concat({
  "%{%v:lua.StatuslineMode()%}",
  "%{%v:lua.StatuslineRecording()%}",
  "%{%v:lua.StatuslineBranch()%}",
  "%{%v:lua.GithubAvatarStatus()%}",
  "%<%{%v:lua.StatuslineIcon()%}%f %h%w%m%r",
  "%=",
  "%{%v:lua.StatuslineKeys()%}",
  "%{v:lua.LspProgressStatus()}",
  "%{%v:lua.StatuslineLsp()%}",
  "%{%v:lua.StatuslineDiagnostics()%}",
  "%{%v:lua.StatuslinePosition()%}",
  "%{%v:lua.StatuslineEncoding()%}",
})
