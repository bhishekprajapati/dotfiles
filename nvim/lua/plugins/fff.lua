return DefineLoaderSpec({
  "https://github.com/dmtrKovalenko/fff",
  name = "fff",
  setup = function()
    vim.api.nvim_create_autocmd("PackChanged", {
      callback = function(ev)
        local name, kind = ev.data.spec.name, ev.data.kind
        if name == "fff" and (kind == "install" or kind == "update") then
          if not ev.data.active then
            vim.cmd.packadd("fff")
          end
          require("fff.download").download_or_build_binary()
        end
      end,
    })

    require("fff.download").ensure_downloaded({}, function(ok, err)
      if not ok then
        vim.schedule(function()
          vim.notify("fff: " .. tostring(err), vim.log.levels.ERROR)
        end)
      end
    end)

    vim.g.fff = {
      lazy_sync = true,
      debug = { enabled = true, show_scores = true },
      hl = { border = "FFFBorder", title = "FloatTitle" },
    }

    vim.keymap.set("n", "  ", function()
      require("fff").find_files()
    end, { desc = "Find files" })

    vim.keymap.set("n", "<leader>/", function()
      require("fff").live_grep()
    end, { desc = "Search Text in Files" })

    vim.keymap.set({ "n", "x" }, "<leader>*", function()
      require("fff").live_grep_under_cursor()
    end, { desc = "Search Word Under Cursor" })
  end,
})
