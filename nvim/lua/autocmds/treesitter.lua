for lang, filetypes in pairs({
  tsx = { "typescriptreact" },
  javascript = { "javascriptreact" },
  bash = { "sh" },
  git_config = { "gitconfig" },
  git_rebase = { "gitrebase" },
  json = { "jsonc" },
}) do
  vim.treesitter.language.register(lang, filetypes)
end

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("NativeTreesitter", {
    clear = true,
  }),

  callback = function(e)
    local fileType = e.match
    local lang = vim.treesitter.language.get_lang(fileType)

    if lang and vim.treesitter.language.add(lang) then
      vim.treesitter.start(e.buf, lang)
    end
  end,
})
