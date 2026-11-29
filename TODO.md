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
