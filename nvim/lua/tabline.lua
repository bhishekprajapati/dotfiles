local function icon_hl(icon_group, selected)
  local base = selected and "TabLineSel" or "TabLine"
  local name = "TabIcon" .. icon_group .. (selected and "Sel" or "")
  local hl = vim.api.nvim_get_hl(0, { name = base, link = false })
  hl.fg = vim.api.nvim_get_hl(0, { name = icon_group, link = false }).fg
  vim.api.nvim_set_hl(0, name, hl)
  return name
end

local git_parts = {
  { key = "added", sign = "+", group = "GitSignsAdd" },
  { key = "changed", sign = "~", group = "GitSignsChange" },
  { key = "removed", sign = "-", group = "GitSignsDelete" },
}

local function git_status(buf, selected, base)
  local status = vim.b[buf].gitsigns_status_dict
  if not status then
    return ""
  end

  local out = {}
  for _, part in ipairs(git_parts) do
    local count = status[part.key] or 0
    if count > 0 then
      table.insert(
        out,
        "%#" .. icon_hl(part.group, selected) .. "#" .. part.sign .. count
      )
    end
  end

  if #out == 0 then
    return ""
  end
  return " " .. table.concat(out, " ") .. base
end

local tab_bufs = {}

local function track(buf, tab)
  if not vim.api.nvim_buf_is_valid(buf) or not vim.bo[buf].buflisted then
    return
  end
  tab = tab or vim.api.nvim_get_current_tabpage()
  tab_bufs[tab] = tab_bufs[tab] or {}
  if not vim.tbl_contains(tab_bufs[tab], buf) then
    table.insert(tab_bufs[tab], buf)
  end
end

local function tab_buffers(tab)
  tab = tab or vim.api.nvim_get_current_tabpage()
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(tab)) do
    track(vim.api.nvim_win_get_buf(win), tab)
  end
  return vim.tbl_filter(function(buf)
    return vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].buflisted
  end, tab_bufs[tab] or {})
end

local function adopt_orphans()
  local owned = {}
  for _, tab in ipairs(vim.api.nvim_list_tabpages()) do
    for _, buf in ipairs(tab_buffers(tab)) do
      owned[buf] = true
    end
  end
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if not owned[buf] then
      track(buf)
    end
  end
end

local function cycle(step)
  local list = tab_buffers()
  if #list == 0 then
    return
  end
  local current = vim.api.nvim_get_current_buf()
  local index = 0
  for i, buf in ipairs(list) do
    if buf == current then
      index = i
    end
  end
  local target = list[1]
  if index > 0 then
    target = list[(index - 1 + step * vim.v.count1) % #list + 1]
  end
  vim.api.nvim_set_current_buf(target)
end

function TablineClick(buf)
  if vim.api.nvim_buf_is_valid(buf) then
    vim.api.nvim_set_current_buf(buf)
  end
end

function Tabline()
  local ok, icons = pcall(require, "mini.icons")
  local current = vim.api.nvim_get_current_buf()
  local parts = {}

  for _, buf in ipairs(tab_buffers()) do
    local name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(buf), ":t")
    if name == "" then
      name = "[No Name]"
    end

    local selected = buf == current
    local base = selected and "%#TabLineSel#" or "%#TabLine#"
    local icon = ""

    if ok then
      local glyph, group = icons.get("file", name)
      icon = "%#" .. icon_hl(group, selected) .. "#" .. glyph .. " " .. base
    end

    local modified = vim.bo[buf].modified and " ●" or ""
    table.insert(
      parts,
      "%"
        .. buf
        .. "@v:lua.TablineClick@"
        .. base
        .. " "
        .. icon
        .. name
        .. git_status(buf, selected, base)
        .. modified
        .. " %X"
    )
  end

  local tab_count = vim.fn.tabpagenr("$")
  local tab_info = ""
  if tab_count > 1 then
    tab_info = "%=%#TabLineSel# tab "
      .. vim.fn.tabpagenr()
      .. "/"
      .. tab_count
      .. " "
  end

  return table.concat(parts) .. "%#TabLineFill#" .. tab_info
end

vim.o.tabline = "%!v:lua.Tabline()"

vim.api.nvim_create_autocmd("User", {
  pattern = "GitSignsUpdate",
  group = vim.api.nvim_create_augroup("TablineGit", { clear = true }),
  command = "redrawtabline",
})

local tabs_group = vim.api.nvim_create_augroup("TablineTabs", { clear = true })

vim.api.nvim_create_autocmd("BufEnter", {
  group = tabs_group,
  callback = function(args)
    track(args.buf)
  end,
})

vim.api.nvim_create_autocmd("BufDelete", {
  group = tabs_group,
  callback = function(args)
    for tab, list in pairs(tab_bufs) do
      tab_bufs[tab] = vim.tbl_filter(function(buf)
        return buf ~= args.buf
      end, list)
    end
  end,
})

vim.api.nvim_create_autocmd("TabClosed", {
  group = tabs_group,
  callback = function()
    for tab in pairs(tab_bufs) do
      if not vim.api.nvim_tabpage_is_valid(tab) then
        tab_bufs[tab] = nil
      end
    end
  end,
})

vim.api.nvim_create_autocmd({ "VimEnter", "SessionLoadPost" }, {
  group = tabs_group,
  callback = adopt_orphans,
})

vim.keymap.set("n", "H", function()
  cycle(-1)
end, { desc = "Previous Buffer in Tab" })
vim.keymap.set("n", "L", function()
  cycle(1)
end, { desc = "Next Buffer in Tab" })
