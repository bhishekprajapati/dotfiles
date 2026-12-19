vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)

    if client and client:supports_method("textDocument/completion") then
      vim.lsp.completion.enable(true, client.id, args.buf, {
        autotrigger = true,
      })
    end

    local buf = args.buf
    nmap(
      "gd",
      vim.lsp.buf.definition,
      { buffer = buf, desc = "Go to Definition" }
    )
    nmap(
      "gD",
      vim.lsp.buf.declaration,
      { buffer = buf, desc = "Go to Declaration" }
    )
    nmap("<leader>cf", function()
      vim.lsp.buf.code_action({
        context = { only = { "source" }, diagnostics = {} },
      })
    end, { buffer = buf, desc = "File Actions" })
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

imap("<C-Space>", function()
  vim.lsp.completion.get()
end)

nmap("<leader>lr", "<cmd>lsp restart<cr>", { desc = "Restart LSP" })
