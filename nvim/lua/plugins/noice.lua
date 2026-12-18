return DefineLoaderSpec({
  "https://github.com/folke/noice.nvim",
  name = "noice",
  setup = function()
    vim.pack.add({ "https://github.com/MunifTanjim/nui.nvim" })

    require("noice").setup({
      cmdline = {
        view = "cmdline_popup",
      },
      messages = {
        view = "mini",
        view_error = "mini",
        view_warn = "mini",
      },
      notify = {
        view = "mini",
      },
      popupmenu = {
        backend = "nui",
      },
      lsp = {
        progress = { enabled = false },
        hover = { enabled = false },
        signature = { enabled = false },
        message = { enabled = false },
      },
      views = {
        cmdline_popup = {
          position = { row = "50%", col = "50%" },
          size = { width = 60, height = "auto" },
          border = { style = "single", padding = { 0, 2 } },
        },
        popupmenu = {
          border = { style = "single", padding = { 0, 1 } },
        },
      },
    })
  end,
})
