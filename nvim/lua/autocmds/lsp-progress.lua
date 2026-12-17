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
  end,
})

local default = vim.api.nvim_get_option_info2("statusline", {}).default
vim.o.statusline = default
  :gsub("%%=", "%%=%%{v:lua.LspProgressStatus()}", 1)
  :gsub("^%%<", "%%<%%{%%v:lua.StatuslineIcon()%%}", 1) .. "%{%v:lua.GithubAvatarStatus()%}"
