local function move_divider(dir)
  return function()
    local vertical = dir == "h" or dir == "l"
    local step = vim.v.count1 * (vertical and 4 or 2)
    local after = vertical and "l" or "j"
    local has_after = vim.fn.winnr(after) ~= vim.fn.winnr()
    local grow = (dir == after) == has_after
    local cmd = (vertical and "vertical resize " or "resize ")
      .. (grow and "+" or "-")
      .. step
    vim.cmd(cmd)
  end
end

imap("jj", "<Esc>", { desc = "Switch to Normal Mode" })

nmap("<leader>s", vim.cmd.Ex, { desc = "Open File Explorer" })
nmap("<C-s>", "<cmd>write<cr>", { desc = "Save Buffer" })
imap("<C-s>", "<Esc><cmd>write<cr>", { desc = "Save Buffer" })

nmap("<leader>|", "<cmd>vsplit<cr>", { desc = "Split Window Side by Side" })
nmap("<leader>-", "<cmd>split<cr>", { desc = "Split Window Top and Bottom" })

nmap("<leader>bd", "<cmd>bd<cr>", { desc = "Close window buffer" })
nmap("<leader>ba", "<cmd>%bd<cr>", { desc = "Close all buffers" })
nmap(
  "<leader>bo",
  '<cmd>%bd|e#|bd#|normal! `"<cr>',
  { desc = "Close other buffers" }
)

map({ "n", "x" }, "<leader>y", '"+y', { desc = "Copy to System Clipboard" })
nmap("<leader>Y", '"+yy', { desc = "Copy Line to System Clipboard" })
map({ "n", "x" }, "<leader>p", '"+p', { desc = "Paste from System Clipboard" })

nmap("<C-h>", "<C-w>h", { desc = "Focus Left Window" })
nmap("<C-j>", "<C-w>j", { desc = "Focus Lower Window" })
nmap("<C-k>", "<C-w>k", { desc = "Focus Upper Window" })
nmap("<C-l>", "<C-w>l", { desc = "Focus Right Window" })

nmap("<C-Up>", move_divider("k"), { desc = "Move Window Divider Up" })
nmap("<C-Down>", move_divider("j"), { desc = "Move Window Divider Down" })
nmap("<C-Left>", move_divider("h"), { desc = "Move Window Divider Left" })
nmap("<C-Right>", move_divider("l"), { desc = "Move Window Divider Right" })

nmap("<A-j>", "<cmd>move .+1<cr>==", { desc = "Move Line Down" })
nmap("<A-k>", "<cmd>move .-2<cr>==", { desc = "Move Line Up" })
xmap("<A-j>", ":move '>+1<cr>gv=gv", { desc = "Move Selection Down" })
xmap("<A-k>", ":move '<-2<cr>gv=gv", { desc = "Move Selection Up" })
imap("<A-j>", "<Esc><cmd>move .+1<cr>==gi", { desc = "Move Line Down" })
imap("<A-k>", "<Esc><cmd>move .-2<cr>==gi", { desc = "Move Line Up" })
