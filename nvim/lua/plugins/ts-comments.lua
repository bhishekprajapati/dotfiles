return DefineLoaderSpec({
  "https://github.com/folke/ts-comments.nvim",
  name = "ts-comments",
  setup = function()
    require("ts-comments").setup()
  end,
})
