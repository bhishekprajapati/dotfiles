#! /usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

banner "Installing hyprland packages..."

install_repo \
  hyprland \
  hyprpaper \
  xdg-desktop-portal-hyprland \
  xdg-desktop-portal-gtk \
  polkit \
  qt5-wayland \
  qt6-wayland \
  sddm \
  kitty \
  rofi \
  mako \
  waybar \
  nautilus \
  grim \
  slurp \
  wl-clipboard \
  brightnessctl \
  playerctl \
  pavucontrol \
  network-manager-applet \
  imagemagick

enable_service sddm

echo "Hyprland packages are installed"
echo "######################################################################################"
