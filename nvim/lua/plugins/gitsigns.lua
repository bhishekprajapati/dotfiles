return DefineLoaderSpec({
  "https://github.com/lewis6991/gitsigns.nvim",
  name = "gitsigns",
  setup = function()
    local gs = require("gitsigns")

    gs.setup({
      signs = {
        add = { text = "▎" },
        change = { text = "▎" },
        delete = { text = "▁" },
        topdelete = { text = "▔" },
        changedelete = { text = "▎" },
        untracked = { text = "┆" },
      },
      attach_to_untracked = true,
      sign_priority = 100,
      preview_config = {
        border = "single",
      },
      on_attach = function(buf)
        local function map(modes, lhs, rhs, desc)
          vim.keymap.set(modes, lhs, rhs, { buffer = buf, desc = desc })
        end

        map("n", "]h", function()
          gs.nav_hunk("next")
        end, "Next Hunk")
        map("n", "[h", function()
          gs.nav_hunk("prev")
        end, "Previous Hunk")

        map("n", "<leader>hs", gs.stage_hunk, "Stage Hunk")
        map("n", "<leader>hr", gs.reset_hunk, "Reset Hunk")
        map("x", "<leader>hs", function()
          gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
        end, "Stage Selection")
        map("x", "<leader>hr", function()
          gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
        end, "Reset Selection")
        map("n", "<leader>hS", gs.stage_buffer, "Stage File")
        map("n", "<leader>hR", gs.reset_buffer, "Reset File")
        map("n", "<leader>hp", gs.preview_hunk_inline, "Preview Hunk")
        map("n", "<leader>hb", function()
          gs.blame_line({ full = true })
        end, "Blame Line")
        map("n", "<leader>hB", gs.blame, "Blame File")
        map("n", "<leader>hd", gs.diffthis, "Diff File")
        map("n", "<leader>hq", function()
          gs.setqflist("all")
        end, "List All Changes")
      end,
    })
  end,
})
