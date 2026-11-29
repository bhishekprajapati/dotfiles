#!/usr/bin/env bash
set -euo pipefail

dir="${WALLPAPER_DIR:-$HOME/Pictures/wallpapers}"
state="${XDG_STATE_HOME:-$HOME/.local/state}/wallpaper"
current="$state/current"
export PATH="$HOME/.local/share/mise/shims:$PATH"

list() {
  find "$dir" -maxdepth 1 -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' -o -iname '*.jxl' \) | sort
}

apply() {
  mkdir -p "${XDG_STATE_HOME:-$HOME/.local/state}/wallust"
  wallust run -q -s "$1" || true
  hyprctl monitors | awk '/^Monitor /{print $2}' | while read -r monitor; do
    for _ in $(seq 50); do
      hyprctl hyprpaper wallpaper "$monitor,$1" >/dev/null 2>&1 && break
      sleep 0.1
    done
  done
  pkill -USR1 -x kitty || true
  makoctl reload || true
  pkill -USR2 -x waybar || true
  hyprctl reload config-only >/dev/null || true
  mkdir -p "$state"
  printf '%s\n' "$1" >"$current"
}

pick() {
  local choice
  choice=$(
    list | while read -r path; do
      printf '%s\0icon\x1f%s\n' "$(basename "$path")" "$path"
    done | rofi -dmenu -i -show-icons -p wallpaper -theme "$HOME/.config/rofi/wallpaper.rasi"
  ) || exit 0
  [[ -n $choice ]] && apply "$dir/$choice"
}

random() {
  local cur="" next
  [[ -f $current ]] && cur=$(<"$current")
  next=$(list | grep -vxF -- "$cur" | shuf -n1 || true)
  [[ -z $next ]] && next=$(list | head -n1)
  [[ -n $next ]] && apply "$next"
}

restore() {
  local path=""
  [[ -f $current ]] && path=$(<"$current")
  if [[ -n $path && -f $path ]]; then
    apply "$path"
  else
    random
  fi
}

case "${1:-pick}" in
pick) pick ;;
random) random ;;
restore) restore ;;
*)
  echo "usage: wallpaper.sh [pick|random|restore]" >&2
  exit 1
  ;;
esac
