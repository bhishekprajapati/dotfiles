#!/usr/bin/env bash
set -euo pipefail

echo "Syncing and upgrading pacman packages..."
sudo pacman -Syu --noconfirm >/dev/null
echo "Pacman packages are upgraded!"

echo "Installing nushell..."
sudo pacman -S --needed --noconfirm nushell >/dev/null
echo "Nushell installed successfully!"

ROOT_DIR="$(dirname "$(realpath "$0")")"

chmod +x "$ROOT_DIR/setup.nu"
echo "Setting up hyprland desktop..."
"$ROOT_DIR/setup.nu"
