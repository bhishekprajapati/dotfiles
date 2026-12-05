local severity = vim.diagnostic.severity

vim.diagnostic.config({
  severity_sort = true,
  update_in_insert = false,
  underline = true,
  virtual_text = {
    spacing = 2,
    prefix = "●",
    source = "if_many",
  },
  signs = {
    text = {
      [severity.ERROR] = "\u{f057}",
      [severity.WARN] = "\u{f071}",
      [severity.INFO] = "\u{f05a}",
      [severity.HINT] = "\u{f0335}",
    },
  },
  float = {
    border = "solid",
    source = true,
    header = "",
  },
})

---@type { [1]: string, [2]: string, [3]: string|function, [4]: vim.keymap.set.Opts? }[]
local map = {
  {
    "n",
    "<leader>dd",
    function()
      vim.diagnostic.open_float({ scope = "line" })
    end,
    { desc = "Show Line Diagnostics" },
  },
  {
    "n",
    "<leader>dq",
    vim.diagnostic.setqflist,
    { desc = "List All Diagnostics" },
  },
  {
    "n",
    "<leader>dl",
    function()
      local lines = vim.diagnostic.config().virtual_lines
      vim.diagnostic.config({
        virtual_lines = not lines and { current_line = true } or false,
        virtual_text = lines and {
          spacing = 2,
          prefix = "●",
          source = "if_many",
        } or false,
      })
    end,
    { desc = "Toggle Diagnostic Lines" },
  },
}

for _, bind in ipairs(map) do
  vim.keymap.set(bind[1], bind[2], bind[3], bind[4])
end

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("DiagnosticHover", { clear = true }),
  callback = function(args)
    vim.keymap.set("n", "K", function()
      local line = vim.api.nvim_win_get_cursor(0)[1] - 1
      if #vim.diagnostic.get(args.buf, { lnum = line }) > 0 then
        vim.diagnostic.open_float({ scope = "line" })
      else
        vim.lsp.buf.hover({ border = "solid" })
      end
    end, { buffer = args.buf, desc = "Diagnostics or Hover" })
  end,
})
