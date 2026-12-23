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

local function mise_npm_pkg(tool, pkg)
  local data = vim.env.MISE_DATA_DIR
    or vim.fs.joinpath(vim.env.HOME, ".local/share/mise")
  local path = vim.fn.glob(
    vim.fs.joinpath(data, "installs", tool, "*/node_modules", pkg),
    false,
    true
  )[1]
  return path and vim.uv.fs_realpath(path)
end

local vue_ls_path =
  mise_npm_pkg("npm-vue-language-server", "@vue/language-server")
local vtsls_tsdk = mise_npm_pkg(
  "npm-vtsls-language-server",
  ".mise/typescript@*/node_modules/typescript/lib"
)

local function tsdk(root)
  local candidates = {
    root and vim.fs.joinpath(root, "node_modules/typescript/lib"),
    vtsls_tsdk,
  }
  for _, dir in pairs(candidates) do
    local real = dir and vim.uv.fs_realpath(dir)
    if real and vim.uv.fs_stat(vim.fs.joinpath(real, "typescript.js")) then
      return real
    end
  end
end

vim.lsp.config("vue_ls", {
  cmd = function(dispatchers, config)
    local cmd = { "vue-language-server", "--stdio" }
    local lib = tsdk((config or {}).root_dir)
    if lib then
      table.insert(cmd, "--tsdk=" .. lib)
    end
    return vim.lsp.rpc.start(cmd, dispatchers)
  end,
})

local function is_vue_project(bufnr)
  return vim.fs.root(bufnr, {
    "nuxt.config.ts",
    "nuxt.config.js",
    "nuxt.config.mjs",
    "node_modules/vue",
  }) ~= nil
end

local tsc_root_dir = vim.lsp.config.tsc.root_dir
vim.lsp.config("tsc", {
  root_dir = function(bufnr, on_dir)
    if not is_vue_project(bufnr) then
      tsc_root_dir(bufnr, on_dir)
    end
  end,
})

local vtsls_root_dir = vim.lsp.config.vtsls.root_dir
vim.lsp.config("vtsls", {
  filetypes = {
    "javascript",
    "javascriptreact",
    "typescript",
    "typescriptreact",
    "vue",
  },
  root_dir = function(bufnr, on_dir)
    if is_vue_project(bufnr) then
      vtsls_root_dir(bufnr, on_dir)
    end
  end,
  settings = {
    vtsls = {
      autoUseWorkspaceTsdk = true,
      tsserver = {
        globalPlugins = {
          {
            name = "@vue/typescript-plugin",
            location = vue_ls_path or "",
            languages = { "vue" },
            configNamespace = "typescript",
            enableForWorkspaceTypeScriptVersions = true,
          },
        },
      },
    },
  },
})

local tailwindcss_root_dir = vim.lsp.config.tailwindcss.root_dir
vim.lsp.config("tailwindcss", {
  root_dir = function(bufnr, on_dir)
    local has_tailwind = vim.fs.root(bufnr, {
      "tailwind.config.js",
      "tailwind.config.cjs",
      "tailwind.config.mjs",
      "tailwind.config.ts",
      "node_modules/tailwindcss",
    })
    if has_tailwind then
      tailwindcss_root_dir(bufnr, on_dir)
    end
  end,
})

vim.lsp.enable({
  "jsonls",
  "tsc",
  "vtsls",
  "vue_ls",
  "eslint",
  "tailwindcss",
  "lua_ls",
  "stylua",
  "oxfmt",
  "bashls",
  "dockerls",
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
