#! /usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
root="$(dirname "${BASH_SOURCE[0]}")/.."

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

install_aur \
  sddm-astronaut-theme

install_system_file "$root/sddm/theme.conf" /etc/sddm.conf.d/theme.conf
install_system_file "$root/sddm/astronaut.conf.user" \
  /usr/share/sddm/themes/sddm-astronaut-theme/Themes/astronaut.conf.user

enable_service sddm

echo "Hyprland packages are installed"
echo "######################################################################################"
