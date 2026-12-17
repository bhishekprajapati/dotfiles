return DefineLoaderSpec({
  "https://github.com/nvim-mini/mini.pairs",
  name = "mini-pairs",
  setup = function()
    require("mini.pairs").setup({
      modes = { insert = true, command = false, terminal = false },
    })
  end,
})
