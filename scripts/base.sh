#! /usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

banner "Base system"

install_repo \
  base-devel \
  curl \
  wget \
  ca-certificates \
  openssl \
  sudo \
  which \
  unzip \
  zip \
  tar \
  gzip \
  zstd \
  file \
  git \
  less \
  usbutils \
  networkmanager \
  mesa \
  vulkan-intel \
  intel-media-driver \
  pipewire \
  pipewire-alsa \
  pipewire-pulse \
  pipewire-jack \
  wireplumber \
  bluez-utils \
  noto-fonts \
  noto-fonts-emoji \
  ttf-dejavu \
  ttf-jetbrains-mono-nerd

install_yay

enable_service NetworkManager

finish "Base system ready"
