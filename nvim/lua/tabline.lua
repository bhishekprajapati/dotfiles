local function icon_hl(icon_group, selected)
  local base = selected and "TabLineSel" or "TabLine"
  local name = "TabIcon" .. icon_group .. (selected and "Sel" or "")
  local fg = vim.api.nvim_get_hl(0, { name = icon_group, link = false }).fg
  local bg = vim.api.nvim_get_hl(0, { name = base, link = false }).bg
  vim.api.nvim_set_hl(0, name, { fg = fg, bg = bg })
  return name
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
          .. modified
          .. " %X"
      )
    end
  end

  return table.concat(parts) .. "%#TabLineFill#"
end

vim.o.tabline = "%!v:lua.Tabline()"

vim.keymap.set("n", "H", "<cmd>bprevious<cr>", { desc = "Previous Buffer" })
vim.keymap.set("n", "L", "<cmd>bnext<cr>", { desc = "Next Buffer" })
