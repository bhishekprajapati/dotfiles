vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if name == "fff" and (kind == "install" or kind == "update") then
      if not ev.data.active then
        vim.cmd.packadd("fff")
      end
      require("fff.download").download_or_build_binary()
    end
  end,
})

vim.pack.add({
  { src = "https://github.com/stevearc/aerial.nvim", name = "aerial" },
  { src = "https://github.com/dmtrKovalenko/fff", name = "fff" },
  { src = "https://github.com/lewis6991/gitsigns.nvim", name = "gitsigns" },
  {
    src = "https://github.com/lukas-reineke/indent-blankline.nvim",
    name = "indent-blankline",
  },
  { src = "https://github.com/nvim-mini/mini.icons", name = "mini-icons" },
  {
    src = "https://github.com/nvim-mini/mini.indentscope",
    name = "mini-indentscope",
  },
  { src = "https://github.com/nvim-mini/mini.pairs", name = "mini-pairs" },
  { src = "https://github.com/MunifTanjim/nui.nvim", name = "nui.nvim" },
  { src = "https://github.com/folke/noice.nvim", name = "noice" },
  { src = "https://github.com/neovim/nvim-lspconfig", name = "nvim-lspconfig" },
  { src = "https://github.com/stevearc/oil.nvim", name = "oil" },
  { src = "https://github.com/folke/persistence.nvim", name = "persistence" },
  { src = "https://github.com/folke/snacks.nvim", name = "snacks" },
  { src = "https://github.com/folke/ts-comments.nvim", name = "ts-comments" },
  { src = "https://github.com/folke/which-key.nvim", name = "which-key" },

  { src = "https://github.com/catppuccin/nvim", name = "theme:catppuccin" },
  {
    src = "https://github.com/projekt0n/github-nvim-theme",
    name = "theme:github",
  },
})
