return DefineLoaderSpec({
  "https://github.com/projekt0n/github-nvim-theme",
  name = "github-theme",
  setup = function()
    require("github-theme").setup({
      options = {
        transparent = true,
      },
    })
  end,
})
