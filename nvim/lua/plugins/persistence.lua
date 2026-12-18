return DefineLoaderSpec({
  "https://github.com/folke/persistence.nvim",
  name = "persistence",
  setup = function()
    local persistence = require("persistence")
    persistence.setup()

    vim.api.nvim_create_autocmd("User", {
      pattern = "PersistenceSavePre",
      group = vim.api.nvim_create_augroup(
        "PersistenceCleanup",
        { clear = true }
      ),
      callback = function()
        for _, picker in
          ipairs(require("snacks").picker.get({ source = "explorer" }))
        do
          picker:close()
        end
        pcall(vim.cmd, "AerialCloseAll")
        pcall(vim.cmd, "%argdelete")
        for _, buf in ipairs(vim.api.nvim_list_bufs()) do
          if vim.bo[buf].filetype == "oil" then
            pcall(vim.api.nvim_buf_delete, buf, { force = true })
          end
        end
      end,
    })

    local map = {
      { "<leader>qs", persistence.load, "Restore Session" },
      { "<leader>qS", persistence.select, "Select Session" },
      {
        "<leader>ql",
        function()
          persistence.load({ last = true })
        end,
        "Restore Last Session",
      },
      { "<leader>qd", persistence.stop, "Don't Save Current Session" },
    }

    for _, bind in ipairs(map) do
      vim.keymap.set("n", bind[1], bind[2], { desc = bind[3] })
    end
  end,
})
