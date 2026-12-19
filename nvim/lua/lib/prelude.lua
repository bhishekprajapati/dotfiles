---@param modes string|string[]
local function make_map(modes)
  ---@param lhs string
  ---@param rhs string|function
  ---@param opts vim.keymap.set.Opts?
  return function(lhs, rhs, opts)
    vim.keymap.set(modes, lhs, rhs, opts)
  end
end

map = vim.keymap.set
nmap = make_map("n")
imap = make_map("i")
xmap = make_map("x")
cmap = make_map("c")
tmap = make_map("t")
vmap = make_map("v")
smap = make_map("s")
