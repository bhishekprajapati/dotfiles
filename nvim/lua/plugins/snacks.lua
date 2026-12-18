local function root_format(item)
  local is_repo = vim.fs.root(item.file, ".git") ~= nil
  return {
    { " ", virtual = true },
    {
      (is_repo and "\u{f401}" or "\u{f0770}") .. "  ",
      is_repo and "SnacksExplorerRootIcon" or "SnacksExplorerRootIconDir",
      virtual = true,
    },
    { vim.fn.fnamemodify(item.file, ":t"), "SnacksExplorerRoot" },
  }
end

local function zed_format(item, picker)
  local fmt = require("snacks").picker.format
  local ret = {}

  if not item.parent then
    return root_format(item)
  end

  local depth = 0
  local node = item.parent
  while node.parent do
    depth = depth + 1
    node = node.parent
  end

  if depth > 0 then
    ret[#ret + 1] = {
      string.rep("│ ", depth),
      "SnacksPickerTree",
      virtual = true,
    }
  end

  local chevron = item.dir and (item.open and "\u{eab4} " or "\u{eab6} ")
    or "  "
  ret[#ret + 1] = { chevron, "SnacksExplorerChevron", virtual = true }

  if item.status then
    fmt.file_git_status(item, picker)
  end

  if item.severity then
    vim.list_extend(ret, fmt.severity(item, picker))
  end

  vim.list_extend(ret, fmt.filename(item, picker))
  return ret
end

return DefineLoaderSpec({
  "https://github.com/folke/snacks.nvim",
  name = "snacks",
  setup = function()
    require("snacks").setup({
      explorer = {
        enabled = true,
        replace_netrw = false,
      },
      picker = {
        enabled = true,
        sources = {
          explorer = {
            hidden = true,
            ignored = true,
            exclude = { ".git" },
            format = zed_format,
            on_show = function(picker)
              local win = picker.list.win.win
              if win and vim.api.nvim_win_is_valid(win) then
                vim.wo[win].winhighlight = table.concat({
                  "Normal:SnacksPickerList",
                  "NormalNC:SnacksPickerList",
                  "NormalFloat:SnacksPickerList",
                  "EndOfBuffer:SnacksPickerList",
                  "CursorLine:SnacksPickerListCursorLine",
                  "WinSeparator:SnacksWinSeparator",
                }, ",")
              end
            end,
            icons = {
              files = { dir = "\u{f024b} ", dir_open = "\u{f0770} " },
            },
            formatters = {
              file = { filename_only = true, git_status_hl = true },
              severity = { pos = "right" },
            },
            layout = {
              preset = "sidebar",
              hidden = { "input" },
              preview = false,
              layout = {
                width = 32,
                min_width = 32,
                border = "none",
              },
            },
            win = {
              list = {
                wo = {
                  fillchars = "eob: ",
                  cursorline = true,
                  number = false,
                  relativenumber = false,
                  signcolumn = "no",
                  statuscolumn = "",
                  foldcolumn = "0",
                  wrap = false,
                },
              },
            },
          },
        },
      },
    })

    vim.keymap.set("n", "<leader>e", function()
      require("snacks").explorer()
    end, { desc = "Toggle File Tree" })
  end,
})
