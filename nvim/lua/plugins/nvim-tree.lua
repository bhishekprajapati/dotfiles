return DefineLoaderSpec({
  "https://github.com/nvim-tree/nvim-tree.lua",
  name = "nvim-tree",
  setup = function()
    vim.pack.add({
      { src = "https://github.com/nvim-mini/mini.icons", name = "mini-icons" },
    })
    require("mini.icons").mock_nvim_web_devicons()

    require("nvim-tree").setup({
      disable_netrw = false,
      hijack_netrw = false,
      hijack_directories = { enable = false },
      sync_root_with_cwd = true,
      update_focused_file = { enable = true },
      view = {
        width = 32,
      },
      renderer = {
        group_empty = true,
        root_folder_label = ":t",
        indent_markers = { enable = true },
      },
      git = {
        enable = true,
        ignore = false,
      },
      filters = {
        dotfiles = false,
        custom = { "^.git$" },
      },
    })

    vim.keymap.set("n", "<leader>e", function()
      require("nvim-tree.api").tree.toggle({ find_file = true, focus = true })
    end, { desc = "Toggle File Tree" })
  end,
})
