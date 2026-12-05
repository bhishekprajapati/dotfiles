return DefineLoaderSpec({
  "https://github.com/folke/which-key.nvim",
  name = "which-key",
  setup = function()
    local wk = require("which-key")

    wk.setup({
      preset = "classic",
      triggers = {},
      win = {
        border = "single",
      },
    })

    wk.add({
      { "<leader>b", group = "Buffer" },
      { "<leader>c", group = "Code" },
      { "<leader>d", group = "Diagnostics" },
      { "<leader>h", group = "Git" },
      { "<leader>l", group = "LSP" },
      { "gr", group = "LSP" },
    })

    vim.keymap.set("n", "<leader>?", function()
      wk.show()
    end, { desc = "Show Keybinds" })
  end,
})
