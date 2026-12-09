#! /usr/bin/env bash

if [[ -t 1 && -z ${NO_COLOR:-} ]]; then
  C_RESET=$'\e[0m' C_BOLD=$'\e[1m' C_DIM=$'\e[2m'
  C_RED=$'\e[31m' C_GREEN=$'\e[32m' C_YELLOW=$'\e[33m' C_BLUE=$'\e[34m' C_MAGENTA=$'\e[35m' C_CYAN=$'\e[36m'
else
  C_RESET='' C_BOLD='' C_DIM='' C_RED='' C_GREEN='' C_YELLOW='' C_BLUE='' C_MAGENTA='' C_CYAN=''
fi

if [[ ${TERM:-} == linux ]]; then
  S_STEP='>' S_OK='+' S_SKIP='-' S_WARN='!' S_FAIL='x' S_PKG='*'
else
  S_STEP='➜' S_OK='✔' S_SKIP='◦' S_WARN='▲' S_FAIL='✘' S_PKG='•'
fi

TRUECOLOR=0
if [[ -n $C_RESET && ${COLORTERM:-} =~ ^(truecolor|24bit)$ ]]; then
  TRUECOLOR=1
fi

GRADIENT_STOPS=(
  150 0 255
  255 0 128
  255 120 0
  255 220 0
)

gradient() {
  local text=$1 offset=${2:-0} span=${3:-0} fallback=${4:-}
  if ((!TRUECOLOR)); then
    printf '%s%s%s' "$fallback" "$text" "$C_RESET"
    return
  fi
  local len=${#text} segments=$((${#GRADIENT_STOPS[@]} / 3 - 1))
  local i t seg local_t a b r g bl
  ((span > 1)) || span=$((len > 1 ? len : 2))
  for ((i = 0; i < len; i++)); do
    t=$(((i + offset) * 1000 * segments / (span - 1)))
    ((t > 1000 * segments)) && t=$((1000 * segments))
    seg=$((t / 1000))
    ((seg >= segments)) && seg=$((segments - 1))
    local_t=$((t - seg * 1000))
    a=$((seg * 3))
    b=$((a + 3))
    r=$((GRADIENT_STOPS[a] + (GRADIENT_STOPS[b] - GRADIENT_STOPS[a]) * local_t / 1000))
    g=$((GRADIENT_STOPS[a + 1] + (GRADIENT_STOPS[b + 1] - GRADIENT_STOPS[a + 1]) * local_t / 1000))
    bl=$((GRADIENT_STOPS[a + 2] + (GRADIENT_STOPS[b + 2] - GRADIENT_STOPS[a + 2]) * local_t / 1000))
    printf '\e[38;2;%d;%d;%dm%s' "$r" "$g" "$bl" "${text:i:1}"
  done
  printf '%s' "$C_RESET"
}

logo() {
  local lines=(
    '     _       _    __ _ _'
    '  __| | ___ | |_ / _(_) | ___  ___'
    ' / _` |/ _ \| __| |_| | |/ _ \/ __|'
    '| (_| | (_) | |_|  _| | |  __/\__ \'
    ' \__,_|\___/ \__|_| |_|_|\___||___/'
  )
  local width=0 line row
  for line in "${lines[@]}"; do
    ((${#line} > width)) && width=${#line}
  done
  printf '\n'
  for row in "${!lines[@]}"; do
    printf '%s' "$C_BOLD"
    gradient "${lines[row]}" "$((row * 2))" "$((width + ${#lines[@]} * 2))" "$C_MAGENTA$C_BOLD"
    printf '\n'
  done
  printf '\n'
}

banner() {
  local title=" $1 "
  local width=$((${#title} + 4))
  local rule
  rule=$(printf '─%.0s' $(seq 1 $((width - 2))))
  printf '\n'
  gradient "╭${rule}╮" 0 "$width" "$C_BLUE"
  printf '\n'
  gradient "│ " 0 "$width" "$C_BLUE"
  printf '%s' "$C_BOLD"
  gradient "$title" 2 "$width" "$C_BOLD"
  gradient " │" "$((width - 2))" "$width" "$C_BLUE"
  printf '\n'
  gradient "╰${rule}╯" 0 "$width" "$C_BLUE"
  printf '\n'
}

step() { printf '  %s%s%s %s\n' "$C_CYAN" "$S_STEP" "$C_RESET" "$1"; }
ok() { printf '  %s%s%s %s\n' "$C_GREEN" "$S_OK" "$C_RESET" "$1"; }
skip() { printf '  %s%s %s%s\n' "$C_DIM" "$S_SKIP" "$1" "$C_RESET"; }
warn() { printf '  %s%s %s%s\n' "$C_YELLOW" "$S_WARN" "$1" "$C_RESET" >&2; }
fail() { printf '  %s%s %s%s\n' "$C_RED" "$S_FAIL" "$1" "$C_RESET" >&2; }

list_packages() {
  local pkg
  for pkg in "$@"; do
    printf '    %s%s%s %s\n' "$C_MAGENTA" "$S_PKG" "$C_RESET" "$pkg"
  done
}

finish() {
  printf '\n  %s%s%s %s' "$C_GREEN" "$S_OK" "$C_RESET" "$C_BOLD"
  gradient "$1" 0 0 "$C_BOLD"
  printf '\n'
}

missing_packages() {
  pacman -T "$@" || true
}

install_repo() {
  local missing
  missing=$(missing_packages "$@")
  if [[ -z $missing ]]; then
    skip "All $# repo packages already installed"
    return
  fi
  mapfile -t missing <<<"$missing"
  step "Installing ${#missing[@]} of $# repo packages"
  list_packages "${missing[@]}"
  sudo pacman -S --needed "${missing[@]}"
  ok "Repo packages installed"
}

install_yay() {
  if command -v yay >/dev/null; then
    skip "yay already installed"
    return
  fi
  step "Building yay from AUR"
  local tmp
  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' RETURN
  git clone --depth 1 https://aur.archlinux.org/yay.git "$tmp/yay"
  (cd "$tmp/yay" && makepkg -si --needed)
  ok "yay installed"
}

install_aur() {
  local missing
  missing=$(missing_packages "$@")
  if [[ -z $missing ]]; then
    skip "All $# AUR packages already installed"
    return
  fi
  mapfile -t missing <<<"$missing"
  if ! command -v yay >/dev/null; then
    fail "yay not found, run base.sh first"
    list_packages "${missing[@]}"
    return 1
  fi
  step "Installing ${#missing[@]} of $# AUR packages"
  list_packages "${missing[@]}"
  yay -S --needed "${missing[@]}"
  ok "AUR packages installed"
}

install_system_file() {
  local src=$1 dest=$2
  if cmp -s "$src" "$dest"; then
    skip "$dest up to date"
    return
  fi
  step "Installing $dest"
  sudo install -Dm644 "$src" "$dest"
  ok "$dest installed"
}

link_config() {
  local src dest=$2
  src=$(realpath "$1")
  if [[ -L $dest && $(readlink "$dest") == "$src" ]]; then
    skip "$dest already linked"
    return
  fi
  if [[ -e $dest || -L $dest ]]; then
    local backup
    backup="$dest.bak.$(date +%Y%m%d%H%M%S)"
    warn "Moving existing $dest to $backup"
    mv "$dest" "$backup"
  fi
  step "Linking $dest"
  mkdir -p "$(dirname "$dest")"
  ln -s "$src" "$dest"
  ok "$dest linked"
}

enable_service() {
  if systemctl is-enabled --quiet "$1" 2>/dev/null; then
    skip "$1 already enabled"
    return
  fi
  step "Enabling $1"
  sudo systemctl enable "$1"
  ok "$1 enabled"
}
