#!/usr/bin/env bash
set -euo pipefail

echo "Syncing and upgrading pacman packages..."
sudo pacman -Syu --noconfirm >/dev/null
echo "Pacman packages are upgraded!"

echo "Installing nushell..."
sudo pacman -S --needed --noconfirm nushell >/dev/null
echo "Nushell installed successfully!"

chmod +x setup.nu
echo "Setting up hyprland desktop..."
./setup.nu
