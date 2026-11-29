#! /usr/bin/env bash

banner() {
  echo "######################################################################################"
  echo "$1"
}

missing_packages() {
  pacman -T "$@" || true
}

install_repo() {
  local missing
  missing=$(missing_packages "$@")
  if [[ -z $missing ]]; then
    echo "All repo packages already installed"
    return
  fi
  echo "Installing: $(echo "$missing" | tr '\n' ' ')"
  mapfile -t missing <<<"$missing"
  sudo pacman -S --needed "${missing[@]}"
}

install_yay() {
  if command -v yay >/dev/null; then
    echo "yay already installed"
    return
  fi
  echo "Installing yay from AUR..."
  local tmp
  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' RETURN
  git clone --depth 1 https://aur.archlinux.org/yay.git "$tmp/yay"
  (cd "$tmp/yay" && makepkg -si --needed)
}

enable_service() {
  if systemctl is-enabled --quiet "$1" 2>/dev/null; then
    echo "$1 already enabled"
    return
  fi
  sudo systemctl enable "$1"
}
