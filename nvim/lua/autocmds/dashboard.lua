local banner = {
  "███████╗███████╗██████╗  ██████╗    ███╗   ██╗██╗   ██╗██╗███╗   ███╗",
  "╚══███╔╝██╔════╝██╔══██╗██╔═══██╗   ████╗  ██║██║   ██║██║████╗ ████║",
  "  ███╔╝ █████╗  ██████╔╝██║   ██║   ██╔██╗ ██║██║   ██║██║██╔████╔██║",
  " ███╔╝  ██╔══╝  ██╔══██╗██║   ██║   ██║╚██╗██║╚██╗ ██╔╝██║██║╚██╔╝██║",
  "███████╗███████╗██║  ██║╚██████╔╝██╗██║ ╚████║ ╚████╔╝ ██║██║ ╚═╝ ██║",
  "╚══════╝╚══════╝╚═╝  ╚═╝ ╚═════╝ ╚═╝╚═╝  ╚═══╝  ╚═══╝  ╚═╝╚═╝     ╚═╝",
}

local function render(buf, win)
  local width = vim.api.nvim_win_get_width(win)
  local height = vim.api.nvim_win_get_height(win)
  local pad =
    math.max(math.floor((width - vim.fn.strdisplaywidth(banner[1])) / 2), 0)
  local top = math.max(math.floor((height - #banner) / 2), 0)

  local lines = {}
  for _ = 1, top do
    table.insert(lines, "")
  end
  for _, line in ipairs(banner) do
    table.insert(lines, string.rep(" ", pad) .. line)
  end

  vim.bo[buf].modifiable = true
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false

  local ns = vim.api.nvim_create_namespace("ZeroDashboard")
  vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
  for i = top, top + #banner - 1 do
    vim.hl.range(buf, ns, "ZeroBanner", { i, 0 }, { i, #lines[i + 1] })
  end
end

local start_dir = vim.fn.argc() == 1
  and vim.fn.isdirectory(vim.fn.argv(0)) == 1
  and vim.fn.fnamemodify(vim.fn.argv(0), ":p")

local function startup_buffer()
  if vim.g.started_with_stdin then
    return nil
  end

  if start_dir then
    local dir_buf = vim.api.nvim_get_current_buf()
    vim.cmd.cd(vim.fn.fnameescape(start_dir))
    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_win_set_buf(0, buf)
    if vim.api.nvim_buf_is_valid(dir_buf) then
      vim.api.nvim_buf_delete(dir_buf, { force = true })
    end
    return buf
  end

  if vim.fn.argc() > 0 then
    return nil
  end

  local buf = vim.api.nvim_get_current_buf()
  if
    vim.api.nvim_buf_get_name(buf) ~= ""
    or vim.bo[buf].modified
    or vim.api.nvim_buf_line_count(buf) > 1
    or vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1] ~= ""
  then
    return nil
  end
  return buf
end

local function open()
  local buf = startup_buffer()
  if not buf then
    return
  end

  local win = vim.api.nvim_get_current_win()
  vim.bo[buf].buftype = "nofile"
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].buflisted = false
  vim.bo[buf].swapfile = false
  vim.bo[buf].filetype = "zero-dashboard"
  vim.b[buf].miniindentscope_disable = true

  local wo = vim.wo[win][0]
  wo.number = false
  wo.relativenumber = false
  wo.cursorline = false
  wo.signcolumn = "no"
  wo.foldcolumn = "0"
  wo.list = false

  render(buf, win)
  vim.cmd.redrawtabline()

  vim.keymap.set("n", "q", "<cmd>qa<cr>", { buffer = buf, nowait = true })

  vim.api.nvim_create_autocmd("VimResized", {
    buffer = buf,
    callback = function()
      if
        vim.api.nvim_win_is_valid(win)
        and vim.api.nvim_win_get_buf(win) == buf
      then
        render(buf, win)
      end
    end,
  })
end

vim.api.nvim_set_hl(0, "ZeroBanner", { link = "Function", default = true })

vim.api.nvim_create_autocmd("StdinReadPre", {
  group = vim.api.nvim_create_augroup("ZeroDashboardStdin", { clear = true }),
  callback = function()
    vim.g.started_with_stdin = true
  end,
})

vim.api.nvim_create_autocmd("VimEnter", {
  group = vim.api.nvim_create_augroup("ZeroDashboard", { clear = true }),
  once = true,
  callback = open,
})
