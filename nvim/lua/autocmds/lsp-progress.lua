pcall(vim.api.nvim_clear_autocmds, { group = "nvim.progress" })

vim.api.nvim_create_autocmd("LspProgress", {
  group = vim.api.nvim_create_augroup("LspProgressEcho", { clear = true }),
  callback = function(ev)
    local value = ev.data.params.value
    if type(value) ~= "table" then
      return
    end

    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    local name = client and client.name or "lsp"
    local title = value.title and (name .. ": " .. value.title) or name
    local message = value.message or "done"
    local room = vim.o.columns - vim.fn.strdisplaywidth(title) - 24

    if vim.fn.strdisplaywidth(message) > room then
      message = room > 1 and vim.fn.strcharpart(message, 0, room - 1) .. "…"
        or ""
    end

    vim.api.nvim_echo({ { message } }, false, {
      id = "lsp." .. ev.data.client_id .. "." .. ev.data.params.token,
      kind = "progress",
      source = "vim.lsp",
      title = title,
      status = value.kind ~= "end" and "running" or "success",
      percent = value.percentage,
    })
  end,
})
