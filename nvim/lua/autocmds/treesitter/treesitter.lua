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

require("nvim-treesitter").install({
  "bash",
  "css",
  "diff",
  "git_config",
  "git_rebase",
  "gitcommit",
  "html",
  "hyprlang",
  "javascript",
  "jsdoc",
  "json",
  "luau",
  "nu",
  "regex",
  "rust",
  "scss",
  "toml",
  "tsx",
  "typescript",
  "vue",
  "yaml",
  "zig",
})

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
