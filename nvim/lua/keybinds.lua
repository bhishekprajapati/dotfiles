---@type { [1]: string|string[], [2]: string, [3]: string|function, [4]: vim.keymap.set.Opts? }[]
local map = {
  { "n", "<leader>s", vim.cmd.Ex, { desc = "Open File Explorer" } },
  { "n", "<C-s>", "<cmd>write<cr>", { desc = "Save Buffer" } },
  { "i", "<C-s>", "<Esc><cmd>write<cr>", { desc = "Save Buffer" } },
  { "i", "jj", "<Esc>", { desc = "Switch to Normal Mode" } },

  {
    "n",
    "<leader>|",
    "<cmd>vsplit<cr>",
    { desc = "Split Window Side by Side" },
  },
  {
    "n",
    "<leader>-",
    "<cmd>split<cr>",
    { desc = "Split Window Top and Bottom" },
  },

  {
    "n",
    "<leader>bd",
    "<cmd>bd<cr>",
    { desc = "Close window buffer" },
  },

  {
    { "n", "x" },
    "<leader>y",
    '"+y',
    { desc = "Copy to System Clipboard" },
  },
  {
    "n",
    "<leader>Y",
    '"+yy',
    { desc = "Copy Line to System Clipboard" },
  },
  {
    { "n", "x" },
    "<leader>p",
    '"+p',
    { desc = "Paste from System Clipboard" },
  },

  { "n", "<C-h>", "<C-w>h", { desc = "Focus Left Window" } },
  { "n", "<C-j>", "<C-w>j", { desc = "Focus Lower Window" } },
  { "n", "<C-k>", "<C-w>k", { desc = "Focus Upper Window" } },
  { "n", "<C-l>", "<C-w>l", { desc = "Focus Right Window" } },

  { "n", "<A-j>", "<cmd>move .+1<cr>==", { desc = "Move Line Down" } },
  { "n", "<A-k>", "<cmd>move .-2<cr>==", { desc = "Move Line Up" } },
  { "x", "<A-j>", ":move '>+1<cr>gv=gv", { desc = "Move Selection Down" } },
  { "x", "<A-k>", ":move '<-2<cr>gv=gv", { desc = "Move Selection Up" } },
  { "i", "<A-j>", "<Esc><cmd>move .+1<cr>==gi", { desc = "Move Line Down" } },
  { "i", "<A-k>", "<Esc><cmd>move .-2<cr>==gi", { desc = "Move Line Up" } },
}

for _, bind in ipairs(map) do
  local modes = bind[1]
  local lhs = bind[2]
  local rhs = bind[3]
  local opts = bind[4]
  vim.keymap.set(modes, lhs, rhs, opts)
end
