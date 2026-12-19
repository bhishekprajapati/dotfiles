vim.o.shell = "nu"

vim.opt.relativenumber = true
vim.opt.number = true
vim.opt.showtabline = 2
vim.opt.laststatus = 3
vim.opt.cmdheight = 0
vim.opt.equalalways = false
vim.opt.showcmd = true
vim.opt.showcmdloc = "statusline"
vim.opt.cursorline = true
vim.opt.cursorlineopt = "number,line"
vim.opt.mousemoveevent = true
vim.opt.pumheight = 12
vim.opt.scrolloff = 6
vim.opt.wrap = false
vim.opt.sidescroll = 1
vim.opt.sidescrolloff = 8
vim.opt.title = true
vim.opt.titlestring = "%t — nvim"
vim.opt.fillchars:append({
  eob = " ",
  vert = "│",
  horiz = "─",
  diff = "╱",
})
vim.opt.expandtab = true
vim.opt.shiftwidth = 2
vim.opt.tabstop = 2
vim.opt.signcolumn = "yes:2"
