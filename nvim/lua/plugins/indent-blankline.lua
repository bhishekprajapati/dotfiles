local levels = {
  { name = "Red", fg = "#ff7b72", dim = "#623637" },
  { name = "Yellow", fg = "#d29922", dim = "#52411b" },
  { name = "Blue", fg = "#79c0ff", dim = "#334e68" },
  { name = "Orange", fg = "#ffa657", dim = "#62452d" },
  { name = "Green", fg = "#7ee787", dim = "#355c3e" },
  { name = "Violet", fg = "#d2a8ff", dim = "#524668" },
}

local current_index

local function scope_color()
  local scope = require("mini.indentscope").get_scope()
  local indent = math.max(scope.border.indent or 0, 0)
  local index = math.floor(indent / vim.fn.shiftwidth()) % #levels + 1
  if index == current_index then
    return
  end
  current_index = index
  vim.api.nvim_set_hl(0, "MiniIndentscopeSymbol", { fg = levels[index].fg })
end

return DefineLoaderSpec({
  "https://github.com/lukas-reineke/indent-blankline.nvim",
  name = "indent-blankline",
  setup = function()
    vim.pack.add({
      {
        src = "https://github.com/nvim-mini/mini.indentscope",
        name = "mini-indentscope",
      },
    })

    local indent_groups = {}
    for _, level in ipairs(levels) do
      table.insert(indent_groups, "IblLevel" .. level.name)
    end

    local hooks = require("ibl.hooks")
    hooks.register(hooks.type.HIGHLIGHT_SETUP, function()
      for _, level in ipairs(levels) do
        vim.api.nvim_set_hl(0, "IblLevel" .. level.name, { fg = level.dim })
      end
    end)

    require("ibl").setup({
      indent = { char = "┊", highlight = indent_groups },
      scope = { enabled = false },
    })

    local indentscope = require("mini.indentscope")
    indentscope.setup({
      symbol = "┊",
      draw = {
        delay = 0,
        animation = indentscope.gen_animation.none(),
      },
      options = { try_as_border = true },
    })

    local scope_group =
      vim.api.nvim_create_augroup("IndentScopeColor", { clear = true })
    vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI", "BufEnter" }, {
      group = scope_group,
      callback = scope_color,
    })
    vim.api.nvim_create_autocmd("ColorScheme", {
      group = scope_group,
      callback = function()
        current_index = nil
        scope_color()
      end,
    })

    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("IndentScopeOff", { clear = true }),
      pattern = {
        "snacks_picker_list",
        "snacks_picker_input",
        "aerial",
        "help",
        "oil",
        "qf",
        "noice",
      },
      callback = function(ev)
        vim.b[ev.buf].miniindentscope_disable = true
      end,
    })
  end,
})
