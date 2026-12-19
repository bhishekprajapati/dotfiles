require("oil").setup({
  default_file_explorer = false,
  columns = {
    "icon",
  },
  delete_to_trash = true,
  skip_confirm_for_simple_edits = true,
})

vim.keymap.set("n", "<leader>s", "<cmd>Oil<cr>", { desc = "Open Oil" })
