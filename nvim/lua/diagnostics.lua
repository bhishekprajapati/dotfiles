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

local severity_names = { "Error", "Warning", "Info", "Hint" }
local severity_hl =
  { "DiagnosticError", "DiagnosticWarn", "DiagnosticInfo", "DiagnosticHint" }
local hover_ns = vim.api.nvim_create_namespace("HoverDiagnostics")

local function diagnostic_lines(buf)
  local line = vim.api.nvim_win_get_cursor(0)[1] - 1
  local diagnostics = vim.diagnostic.get(buf, { lnum = line })
  table.sort(diagnostics, function(a, b)
    return a.severity < b.severity
  end)

  local lines, marks = {}, {}
  for _, d in ipairs(diagnostics) do
    local source = d.source and (" `" .. d.source .. "`") or ""
    local message = vim.split(d.message, "\n", { trimempty = true })
    message[1] = "**"
      .. severity_names[d.severity]
      .. "**"
      .. source
      .. ": "
      .. (message[1] or "")
    for _, text in ipairs(message) do
      table.insert(lines, text)
      table.insert(marks, { row = #lines - 1, hl = severity_hl[d.severity] })
    end
  end
  return lines, marks
end

local function hover_with_diagnostics(buf)
  local lines, marks = diagnostic_lines(buf)

  local params = function(client)
    return vim.lsp.util.make_position_params(0, client.offset_encoding)
  end

  vim.lsp.buf_request_all(buf, "textDocument/hover", params, function(results)
    local hover = {}
    for _, res in pairs(results) do
      if res.result and res.result.contents then
        vim.list_extend(
          hover,
          vim.lsp.util.convert_input_to_markdown_lines(res.result.contents)
        )
      end
    end

    if vim.trim(table.concat(hover, "")) == "" then
      hover = {}
    end
    if #lines > 0 and #hover > 0 then
      table.insert(lines, "---")
    end
    vim.list_extend(lines, hover)

    if #lines == 0 then
      return
    end
    local float_buf = vim.lsp.util.open_floating_preview(lines, "markdown", {
      border = "solid",
      focus_id = "textDocument/hover",
    })
    for _, mark in ipairs(marks) do
      local text = vim.api.nvim_buf_get_lines(
        float_buf,
        mark.row,
        mark.row + 1,
        false
      )[1] or ""
      vim.api.nvim_buf_set_extmark(float_buf, hover_ns, mark.row, 0, {
        end_col = #text,
        hl_group = mark.hl,
        priority = 200,
      })
    end
  end)
end

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("DiagnosticHover", { clear = true }),
  callback = function(args)
    vim.keymap.set("n", "K", function()
      hover_with_diagnostics(args.buf)
    end, { buffer = args.buf, desc = "Hover with Diagnostics" })
  end,
})
