# TODO

## Replace waybar with AGS for the top bar

Keep waybar running until the AGS bar fully replaces it.

- [ ] Install AGS and the Astal libraries (add them to `scripts/hyprland.sh`)
- [ ] Create `ags/` in dotfiles and symlink it to `~/.config/ags`
- [ ] Build the bar with the same modules as waybar
  - [ ] Workspaces (AstalHyprland), scroll to switch
  - [ ] Clock with calendar tooltip
  - [ ] Tray (AstalTray)
  - [ ] Volume (AstalWp): click opens pavucontrol, right-click mutes, scroll changes volume
  - [ ] Network (AstalNetwork)
- [ ] Style it to match the current look: floating, rounded, 85% opacity, JetBrains Mono
- [ ] Add a wallust template for AGS colors in `~/.local/state/wallust/`, with defaults in the repo
- [ ] Reload AGS styles from `hypr/scripts/wallpaper.sh` on wallpaper change
- [ ] Add a blur `layer_rule` for the AGS bar namespace in `hypr/conf/layers.lua`
- [ ] Swap `waybar` for `ags run` in `hypr/conf/autostart.lua`
- [ ] Remove waybar: `waybar/`, its wallust template and toml entry, the blur rule, and the package in `scripts/hyprland.sh`

## Later

- [ ] Replace mako with AGS notifications (AstalNotifd); stop and remove mako first
- [ ] Replace rofi launcher and wallpaper picker with AGS (AstalApps)

## Neovim

One item at a time. Understand each change before moving on.

### Study the current setup first

- [ ] `init.lua` and `lua/utils.lua`: how `DefineLoaderSpec` and `vim.pack` load plugins
- [ ] `lua/options.lua`, `lua/keybinds.lua`, `lua/diagnostics.lua`
- [ ] `lua/plugins/nvim-lspconfig.lua`: LSP setup, completion, `gd`, `K`, built-in `gr*` keys
- [ ] `lua/autocmds/`: theme-proof highlights and LSP progress in the statusline
- [ ] `lua/tabline.lua`: buffer tabline, icons, git status
- [ ] Plugins: fff, oil, nvim-tree, aerial, gitsigns, noice, which-key
- [ ] Practice gitsigns keys: `]h` `[h` `<leader>hp` `<leader>hs` `<leader>hr` `<leader>hb`
- [ ] Practice outline keys: `gO`, `Ctrl-j`/`Ctrl-k`, `zM`/`zR`, `{`/`}`, `[[`/`]]`
- [ ] Practice built-ins: `gcc`/`gc` comments, `Ctrl-o`/`Ctrl-i` jumps, `:packadd nvim.undotree`

### New features

- [ ] Project-wide search and replace (grug-far.nvim)
- [ ] Terminal toggle with built-in `:terminal` for `cargo run`, tests, git
- [ ] Session restore per project with built-in `:mksession`
- [ ] Full diff and file history view (diffview.nvim)
- [ ] Code-aware selections like `vaf`, `vac` (nvim-treesitter-textobjects)
- [ ] Fast jumping to any visible spot (flash.nvim)
- [ ] Auto pairs and surround (mini.pairs, mini.surround)
- [ ] Maybe: `{`/`}` in code jump between functions via aerial
