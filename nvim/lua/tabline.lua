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

function TablineClick(buf)
  if vim.api.nvim_buf_is_valid(buf) then
    vim.api.nvim_set_current_buf(buf)
  end
end

function Tabline()
  local ok, icons = pcall(require, "mini.icons")
  local current = vim.api.nvim_get_current_buf()
  local parts = {}

  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.bo[buf].buflisted then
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

vim.keymap.set("n", "H", "<cmd>bprevious<cr>", { desc = "Previous Buffer" })
vim.keymap.set("n", "L", "<cmd>bnext<cr>", { desc = "Next Buffer" })
