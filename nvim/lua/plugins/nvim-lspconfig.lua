return DefineLoaderSpec({
  "https://github.com/neovim/nvim-lspconfig",
  name = "nvim-lspconfig",
  setup = function()
    vim.api.nvim_create_autocmd("LspAttach", {
      callback = function(args)
        local client = vim.lsp.get_client_by_id(args.data.client_id)

        if client and client:supports_method("textDocument/completion") then
          vim.lsp.completion.enable(true, client.id, args.buf, {
            autotrigger = true,
          })
        end

        local function map(modes, lhs, rhs, desc)
          vim.keymap.set(modes, lhs, rhs, { buffer = args.buf, desc = desc })
        end

        map("n", "gd", vim.lsp.buf.definition, "Go to Definition")
        map("n", "gD", vim.lsp.buf.declaration, "Go to Declaration")
        map("n", "<leader>cf", function()
          vim.lsp.buf.code_action({
            context = { only = { "source" }, diagnostics = {} },
          })
        end, "File Actions")
      end,
    })

    vim.opt.completeopt = { "menu", "menuone", "noinsert" }

    vim.lsp.config("rust_analyzer", {
      settings = {
        ["rust-analyzer"] = {
          check = { command = "clippy" },
        },
      },
    })

    vim.lsp.config("stylua", {
      filetypes = { "lua", "luau" },
    })

    vim.lsp.enable({
      "jsonls",
      "tsc",
      "lua_ls",
      "stylua",
      "oxfmt",
      "bashls",
      "nushell",
      "rumdl",
      "taplo",
      "yamlls",
      "cssls",
      "html",
      "hyprls",
      "rust_analyzer",
      "luau_lsp",
    })

    vim.keymap.set("i", "<C-Space>", function()
      vim.lsp.completion.get()
    end)

    vim.keymap.set(
      "n",
      "<leader>lr",
      "<cmd>lsp restart<cr>",
      { desc = "Restart LSP" }
    )
  end,
})
