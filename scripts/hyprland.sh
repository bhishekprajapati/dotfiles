#! /usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
root="$(dirname "${BASH_SOURCE[0]}")/.."

banner "Hyprland desktop"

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
  zed \
  grim \
  slurp \
  wl-clipboard \
  brightnessctl \
  playerctl \
  pavucontrol \
  network-manager-applet \
  imagemagick \
  hyprsunset

install_aur \
  sddm-astronaut-theme

install_system_file "$root/sddm/theme.conf" /etc/sddm.conf.d/theme.conf
install_system_file "$root/sddm/astronaut.conf.user" \
  /usr/share/sddm/themes/sddm-astronaut-theme/Themes/astronaut.conf.user

link_config "$root/zed" "$HOME/.config/zed"

enable_service sddm

finish "Hyprland desktop ready"
