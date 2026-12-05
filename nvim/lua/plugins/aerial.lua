return DefineLoaderSpec({
  "https://github.com/stevearc/aerial.nvim",
  name = "aerial",
  setup = function()
    require("aerial").setup({
      backends = { "lsp", "treesitter", "markdown", "man" },
      layout = {
        default_direction = "right",
        placement = "edge",
        min_width = 28,
        max_width = { 40, 0.25 },
      },
      attach_mode = "global",
      show_guides = true,
      highlight_on_hover = true,
      autojump = false,
    })

    vim.keymap.set(
      "n",
      "gO",
      "<cmd>AerialToggle right<cr>",
      { desc = "Toggle Outline" }
    )
  end,
})
