#!/usr/bin/env bash
set -euo pipefail

dir="${WALLPAPER_DIR:-$HOME/Pictures/wallpapers}"
state="${XDG_STATE_HOME:-$HOME/.local/state}/wallpaper"
colors="${XDG_STATE_HOME:-$HOME/.local/state}/wallust"
current="$state/current"
theme="$state/theme"
defaults="${XDG_CONFIG_HOME:-$HOME/.config}/wallust/defaults"
export PATH="$HOME/.local/share/mise/shims:$PATH"

# Copy the committed default theme into place for any color file wallust
# hasn't generated yet, so every app starts even without wallpapers.
seed() {
  mkdir -p "$colors"
  cp --update=none "$defaults"/* "$colors"/
}

list() {
  find -L "$dir" -maxdepth 1 -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' -o -iname '*.jxl' \) | sort
}

set_wallpaper() {
  hyprctl monitors | awk '/^Monitor /{print $2}' | while read -r monitor; do
    for _ in $(seq 50); do
      hyprctl hyprpaper wallpaper "$monitor,$1" >/dev/null 2>&1 && break
      sleep 0.1
    done
  done
  mkdir -p "$state"
  printf '%s\n' "$1" >"$current"
}

set_theme() {
  mkdir -p "$colors"
  wallust run -q -s "$1" || true
  pkill -USR1 -x kitty || true
  makoctl reload || true
  pkill -USR2 -x waybar || true
  hyprctl reload config-only >/dev/null || true
  mkdir -p "$state"
  printf '%s\n' "$1" >"$theme"
}

pick() {
  local choice code=0
  choice=$(
    list | while read -r path; do
      printf '%s\0icon\x1f%s\n' "$(basename "$path")" "$path"
    done | rofi -dmenu -i -show-icons -p wallpaper \
      -mesg "Enter: wallpaper   Shift+Enter: wallpaper + theme" \
      -kb-accept-alt "" -kb-custom-1 "Shift+Return" \
      -theme "$HOME/.config/rofi/wallpaper.rasi"
  ) || code=$?
  [[ -z $choice ]] && exit 0
  case $code in
  0) set_wallpaper "$dir/$choice" ;;
  10)
    set_wallpaper "$dir/$choice"
    set_theme "$dir/$choice"
    ;;
  esac
}

random() {
  local cur="" next
  [[ -f $current ]] && cur=$(<"$current")
  next=$(list | grep -vxF -- "$cur" | shuf -n1 || true)
  [[ -z $next ]] && next=$(list | head -n1)
  [[ -n $next ]] && set_wallpaper "$next"
}

restore() {
  local path="" source=""
  seed
  [[ -f $current ]] && path=$(<"$current")
  if [[ -n $path && -f $path ]]; then
    set_wallpaper "$path"
  else
    random || true
    [[ -f $current ]] && path=$(<"$current")
  fi
  [[ -n $path ]] || exit 0
  if [[ ! -f $colors/kitty.conf ]]; then
    [[ -f $theme ]] && source=$(<"$theme")
    [[ -n $source && -f $source ]] || source=$path
    set_theme "$source"
  fi
}

case "${1:-pick}" in
pick) pick ;;
random) random ;;
restore) restore ;;
seed) seed ;;
*)
  echo "usage: wallpaper.sh [pick|random|restore|seed]" >&2
  exit 1
  ;;
esac
