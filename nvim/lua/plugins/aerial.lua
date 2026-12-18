local symbol_kinds = {
  "Class",
  "Constant",
  "Constructor",
  "Enum",
  "EnumMember",
  "Field",
  "Function",
  "Interface",
  "Method",
  "Module",
  "Namespace",
  "Package",
  "Property",
  "Struct",
  "TypeParameter",
}

local panel_winhighlight = table.concat({
  "Normal:AerialPanel",
  "NormalNC:AerialPanel",
  "EndOfBuffer:AerialPanel",
  "CursorLine:AerialCursorLine",
  "WinSeparator:AerialWinSeparator",
}, ",")

return DefineLoaderSpec({
  "https://github.com/stevearc/aerial.nvim",
  name = "aerial",
  setup = function()
    local aerial = require("aerial")

    aerial.setup({
      backends = { "lsp", "treesitter", "markdown", "man" },
      layout = {
        default_direction = "right",
        placement = "edge",
        min_width = 28,
        max_width = { 40, 0.25 },
        resize_to_content = true,
        win_opts = {
          winhighlight = panel_winhighlight,
          cursorline = true,
          number = false,
          relativenumber = false,
          signcolumn = "no",
          statuscolumn = "",
          foldcolumn = "0",
          fillchars = "eob: ",
          wrap = false,
        },
      },
      attach_mode = "global",
      filter_kind = {
        ["_"] = symbol_kinds,
        json = false,
        jsonc = false,
        yaml = false,
        toml = false,
        markdown = false,
      },
      icons = {
        Collapsed = "\u{eab6} ",
      },
      show_guides = true,
      guides = {
        mid_item = "│ ",
        last_item = "│ ",
        nested_top = "│ ",
        whitespace = "  ",
      },
      highlight_mode = "full_width",
      highlight_closest = true,
      highlight_on_hover = true,
      highlight_on_jump = 300,
      autojump = false,
      post_jump_cmd = "normal! zz",
      close_on_select = false,
      update_events = "TextChanged,InsertLeave,BufWritePost",
      lsp = {
        diagnostics_trigger_update = true,
        update_delay = 200,
      },
      treesitter = { update_delay = 200 },
      markdown = { update_delay = 200 },
      float = {
        border = "single",
        relative = "win",
        max_height = 0.8,
      },
      nav = {
        border = "single",
        max_height = 0.8,
        min_height = { 12, 0.2 },
        max_width = 0.6,
        min_width = { 0.25, 24 },
        preview = true,
        autojump = false,
        win_opts = {
          cursorline = true,
          winblend = 0,
        },
      },
      on_attach = function(bufnr)
        vim.keymap.set("n", "[[", "<cmd>AerialPrev<cr>", {
          buffer = bufnr,
          desc = "Previous Symbol",
        })
        vim.keymap.set("n", "]]", "<cmd>AerialNext<cr>", {
          buffer = bufnr,
          desc = "Next Symbol",
        })
      end,
    })

    vim.keymap.set(
      "n",
      "gO",
      "<cmd>AerialToggle right<cr>",
      { desc = "Toggle Outline" }
    )

    vim.keymap.set("n", "<leader>o", function()
      if not require("aerial.backends").get() then
        vim.notify("No outline for this file", vim.log.levels.WARN)
        return
      end
      aerial.nav_toggle()
    end, { desc = "Symbol Navigator" })

    vim.keymap.set("n", "<leader>O", function()
      require("aerial.snacks").pick_symbol()
    end, { desc = "Search Symbols" })
  end,
})
