# Roadmap

## Build

- In-editor AI for precise, scoped work: explain a selected snippet, make
  surgical edits to a selection without leaving nvim. Reference:
  ThePrimeagen/99 (https://github.com/ThePrimeagen/99).
  1. Use 99 for a couple of weeks; note what fits and what gets in the way.
  2. Then decide: keep it, or read the repo (lua/99/) and build my own.
  99 drives an agent CLI (OpenCode or Claude Code) as the provider, has
  `search` (results into quickfix) and `@file` / `#rule` context references.

## Leftovers

- Terminal workflow (start with `:term`, decide on a toggle later).
- `<C-\><C-n>` doesn't leave terminal mode: run `kitten show-key -m kitty`
  and insert-mode `Ctrl+v Ctrl+\` to see what arrives.
- Work machine: `:packupdate ++lockfile` after every pull.
- Remove stale clones: `vim.pack.del({ "catppuccin", "github-theme", "nvim-tree" })`.
- Dead mapping: `<leader>s` → `:Ex` in keybinds.lua (oil overrides it).
- Delete the commented-out plugin groups in lua/themes/github.lua.
