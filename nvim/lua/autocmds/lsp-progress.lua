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
  n = { "N", "#58a6ff" },
  i = { "I", "#56d364" },
  v = { "V", "#d2a8ff" },
  V = { "V", "#d2a8ff" },
  ["\22"] = { "V", "#d2a8ff" },
  s = { "S", "#ffa657" },
  S = { "S", "#ffa657" },
  ["\19"] = { "S", "#ffa657" },
  R = { "R", "#ff7b72" },
  c = { "C", "#ffa657" },
  t = { "T", "#39c5cf" },
  r = { "P", "#39c5cf" },
  ["!"] = { "!", "#39c5cf" },
}

local mode_groups = {}

function StatuslineMode()
  local mode = vim.api.nvim_get_mode().mode
  local entry = modes[mode:sub(1, 1)] or modes.n
  if mode:sub(1, 2) == "no" then
    entry = { "O", modes.n[2] }
  end

  local label, color = entry[1], entry[2]
  local name = "StatusMode" .. color:sub(2)
  if not mode_groups[name] then
    vim.api.nvim_set_hl(0, name, { fg = "#0d1117", bg = color, bold = true })
    mode_groups[name] = true
  end

  return "%#" .. name .. "# " .. label .. " %* "
end

local icon_groups = {}

function StatuslineIcon()
  local ok, icons = pcall(require, "mini.icons")
  local filetype = vim.bo.filetype
  if not ok or filetype == "" then
    return ""
  end

  local glyph, group = icons.get("filetype", filetype)
  local name = "StatusIcon" .. group
  if not icon_groups[name] then
    local hl = vim.api.nvim_get_hl(0, { name = "StatusLine", link = false })
    hl.fg = vim.api.nvim_get_hl(0, { name = group, link = false }).fg
    vim.api.nvim_set_hl(0, name, hl)
    icon_groups[name] = true
  end
  return "%#" .. name .. "#" .. glyph .. "%* "
end

vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("StatuslineIcon", { clear = true }),
  callback = function()
    icon_groups = {}
    mode_groups = {}
  end,
})

vim.api.nvim_create_autocmd("ModeChanged", {
  group = vim.api.nvim_create_augroup("StatuslineMode", { clear = true }),
  callback = function()
    vim.cmd.redrawstatus()
  end,
})

local default = vim.api.nvim_get_option_info2("statusline", {}).default
vim.o.statusline = "%{%v:lua.StatuslineMode()%}"
  .. default
    :gsub("%%=", "%%=%%{v:lua.LspProgressStatus()}", 1)
    :gsub("^%%<", "%%<%%{%%v:lua.StatuslineIcon()%%}", 1)
  .. "%{%v:lua.GithubAvatarStatus()%}"
