if vim.env.KITTY_WINDOW_ID == nil or vim.env.TMUX ~= nil then
  return
end

local opacity = 0.97

local function set_opacity(toggle)
  local cmd = vim.json.encode({
    cmd = "set-background-opacity",
    version = { 0, 51, 1 },
    no_response = true,
    payload = { opacity = opacity, toggle = toggle },
  })
  pcall(vim.api.nvim_ui_send, "\27P@kitty-cmd" .. cmd .. "\27\\")
end

local group = vim.api.nvim_create_augroup("KittyOpacity", { clear = true })

vim.api.nvim_create_autocmd({ "UIEnter", "VimResume" }, {
  group = group,
  callback = function()
    set_opacity(false)
  end,
})

vim.api.nvim_create_autocmd({ "VimLeavePre", "VimSuspend" }, {
  group = group,
  callback = function()
    set_opacity(true)
  end,
})
