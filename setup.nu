#!/usr/bin/env nu

# Symlink `link` -> `target`, backing up whatever was there before.
# Re-running is a no-op when the link already points at `target`.
def link-config [target: path, link: path] {
  if ($link | path type) == null {
    ln -s $target $link
    return
  }

  if ($link | path expand) == ($target | path expand) {
    print $"($link) is already linked, skipping"
    return
  }

  let path_to_bak = $"($link).bak.(date now | into int)"
  print $"Backing up existing ($link) at ($path_to_bak)"
  mv $link $path_to_bak
  ln -s $target $link
}

def main [] {
  let ROOT_DIR = $env.FILE_PWD
  let CONFIG_DIR = $env.XDG_CONFIG_HOME? | default ($env.HOME | path join ".config")
  mkdir $CONFIG_DIR

  print "Installing base packages..."
  (
    sudo pacman -S --needed --noconfirm
      base-devel
      git
      mise
      curl
      wget
      ca-certificates
      openssl
      sudo
      which
      unzip
      zip
      tar
      gzip
      zstd
      file
      less
      usbutils
      networkmanager
      mesa
      pipewire
      pipewire-alsa
      pipewire-pulse
      pipewire-jack
      wireplumber
      bluez-utils
      noto-fonts
      noto-fonts-emoji
      ttf-dejavu
      ttf-jetbrains-mono-nerd
      out> /dev/null
  )
  print "Core packages installed!"

  print "Installing GPU drivers..."
  let gpu_vendors = glob --follow-symlinks /sys/class/drm/card*/device/vendor | each { open --raw $in | str trim } | uniq
  if "0x8086" in $gpu_vendors {
    sudo pacman -S --needed --noconfirm vulkan-intel intel-media-driver out> /dev/null
    print "Intel GPU drivers installed!"
  }
  if "0x1002" in $gpu_vendors {
    sudo pacman -S --needed --noconfirm vulkan-radeon out> /dev/null
    print "AMD GPU drivers installed!"
  }
  if "0x10de" in $gpu_vendors {
    print "NVIDIA GPU found: install the right driver for your card manually (see wiki.archlinux.org/title/NVIDIA)"
  }

  print "Installing desktop core..."
  (
    sudo pacman -S --needed --noconfirm
      hyprland
      hyprpaper
      xdg-desktop-portal-hyprland
      xdg-desktop-portal-gtk
      polkit
      qt5-wayland
      qt6-wayland
      sddm
      kitty
      rofi
      mako
      waybar
      nautilus
      zed
      grim
      slurp
      wl-clipboard
      brightnessctl
      playerctl
      pavucontrol
      network-manager-applet
      imagemagick
      hyprsunset
      neovide
      gnome-keyring
      xdg-user-dirs
      proton-vpn-gtk-app
      proton-vpn-cli
      out> /dev/null
  )
  print "Done!"

  print "Installing extra tools and apps..."
  (
    sudo pacman -S --needed --noconfirm
      btop
      fzf
      fastfetch
      tldr
      duf
      smartmontools
      lua-language-server
      luarocks
      zathura
      zathura-pdf-poppler
      vlc
      vlc-plugin-ffmpeg
      firefox
      out> /dev/null
  )
  print "Extra tools and apps installed!"

  if (findmnt -no FSTYPE / | str trim) == "btrfs" {
    print "Installing btrfs snapshot tools..."
    sudo pacman -S --needed --noconfirm snapper snap-pac btrfs-assistant out> /dev/null
    print "btrfs snapshot tools installed!"
  }

  if (which yay | is-empty) {
    print "Building yay from AUR..."
    let tmp = mktemp -d
    git clone --quiet --depth 1 https://aur.archlinux.org/yay-bin.git $tmp
    cd $tmp
    makepkg -si --needed --noconfirm out> /dev/null
    cd $ROOT_DIR
    rm -rf $tmp
    print "yay installed!"
  }

  print "Installing AUR packages..."
  (
    yay -S --needed --noconfirm
      sddm-astronaut-theme
      brave-bin
      helium-browser-bin
      out> /dev/null
  )
  print "AUR packages installed!"

  print "Installing sddm theme..."
  sudo install -Dm644 ([$ROOT_DIR sddm theme.conf] | path join) /etc/sddm.conf.d/theme.conf
  (
    sudo install -Dm644
      ([$ROOT_DIR sddm astronaut.conf.user] | path join)
      /usr/share/sddm/themes/sddm-astronaut-theme/Themes/astronaut.conf.user
  )
  print "sddm theme installed!"

  print "Enabling services..."
  sudo systemctl enable --quiet NetworkManager sddm proton.VPN
  print "Services enabled!"

  print "Creating symlinks for config files..."
  for config_name in [
    "btop"
    "hypr"
    "kitty"
    "mako"
    "mise"
    "neovide"
    "nushell"
    "nvim"
    "rofi"
    "starship.toml"
    "wallust"
    "waybar"
    "zed"
  ] {
    link-config ([$ROOT_DIR $config_name] | path join) ([$CONFIG_DIR $config_name] | path join)
  }

  link-config ([$ROOT_DIR ".bashrc"] | path join) ([$env.HOME ".bashrc"] | path join)

  print "Installing mise tools..."
  mise install --yes
  print "mise tools installed!"

  let wallpapers_dir = [$env.HOME Pictures wallpapers] | path join
  if ([$wallpapers_dir .git] | path join | path exists) {
    print "Wallpapers already cloned, skipping"
  } else if ($wallpapers_dir | path exists) and (ls -a $wallpapers_dir | is-not-empty) {
    print $"($wallpapers_dir) exists but is not a git repo, skipping clone"
  } else {
    print "Cloning wallpapers..."
    if (mise x -- gh auth status | complete).exit_code != 0 {
      mise x -- gh auth login
    }
    mise x -- gh repo clone bhishekprajapati/wallpapers $wallpapers_dir
    print "Wallpapers cloned!"
  }
}
