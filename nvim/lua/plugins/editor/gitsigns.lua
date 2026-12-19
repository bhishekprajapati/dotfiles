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
    nmap("]h", function()
      gs.nav_hunk("next")
    end, { buffer = buf, desc = "Next Hunk" })
    nmap("[h", function()
      gs.nav_hunk("prev")
    end, { buffer = buf, desc = "Previous Hunk" })

    nmap("<leader>hs", gs.stage_hunk, { buffer = buf, desc = "Stage Hunk" })
    nmap("<leader>hr", gs.reset_hunk, { buffer = buf, desc = "Reset Hunk" })
    xmap("<leader>hs", function()
      gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
    end, { buffer = buf, desc = "Stage Selection" })
    xmap("<leader>hr", function()
      gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
    end, { buffer = buf, desc = "Reset Selection" })
    nmap("<leader>hS", gs.stage_buffer, { buffer = buf, desc = "Stage File" })
    nmap("<leader>hR", gs.reset_buffer, { buffer = buf, desc = "Reset File" })
    nmap(
      "<leader>hp",
      gs.preview_hunk_inline,
      { buffer = buf, desc = "Preview Hunk" }
    )
    nmap("<leader>hb", function()
      gs.blame_line({ full = true })
    end, { buffer = buf, desc = "Blame Line" })
    nmap("<leader>hB", gs.blame, { buffer = buf, desc = "Blame File" })
    nmap("<leader>hd", gs.diffthis, { buffer = buf, desc = "Diff File" })
    nmap("<leader>hq", function()
      gs.setqflist("all")
    end, { buffer = buf, desc = "List All Changes" })
  end,
})
