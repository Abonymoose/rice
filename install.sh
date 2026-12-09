#!/bin/bash
# rice install script - clone, symlink, install deps

set -e

echo "Installing rice..."

# Clone repo
if [ ! -d ~/.rice ]; then
  git clone https://github.com/Abonymoose/rice.git ~/.rice
fi

cd ~/.rice
git pull origin main

# Create symlinks
mkdir -p ~/.config ~/.local/share/applications
ln -sfn ~/.rice/.config/i3 ~/.config/i3
ln -sfn ~/.rice/.config/polybar ~/.config/polybar
ln -sfn ~/.rice/.config/rofi ~/.config/rofi
ln -sfn ~/.rice/.config/picom ~/.config/picom
ln -sfn ~/.rice/.config/alacritty ~/.config/alacritty
ln -sfn ~/.rice/.config/kitty ~/.config/kitty
ln -sfn ~/.rice/.config/cava ~/.config/cava
ln -sfn ~/.rice/.config/dunst ~/.config/dunst
ln -sfn ~/.rice/.config/fastfetch ~/.config/fastfetch
ln -sf ~/.rice/.Xresources ~/.Xresources
ln -sfn ~/.rice/wallpaper ~/.config/wallpaper
mkdir -p ~/.local/share/applications
ln -sf ~/.rice/.local/share/applications/bluetooth-manager.desktop ~/.local/share/applications/
ln -sf ~/.rice/.local/share/applications/volume-manager.desktop ~/.local/share/applications/

# Make scripts executable
chmod +x ~/.config/rofi/scripts/*.sh ~/.config/i3/*.sh ~/.config/polybar/scripts/*.sh

# Install dependencies
sudo xbps-install -S i3 polybar rofi picom alacritty kitty feh cava cmus lf yazi firefox badwolf pulseaudio htop ncdu bluez bluez-alsa xorg-server xorg-input-libinput fastfetch maim xclip i3lock xss-lock dunst libnotify brightnessctl

# Optional: extra tools yazi's preview/search features can use
sudo xbps-install -S ffmpeg 7zip jq poppler fd ripgrep fzf zoxide resvg ImageMagick

echo "Rice installed! Start i3 with: startx"
