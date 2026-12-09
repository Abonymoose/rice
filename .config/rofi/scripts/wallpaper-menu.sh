#!/bin/sh
# rice - wallpaper picker/cycler. Usage: wallpaper-menu.sh pick|next
# Reads from ~/.rice/wallpaper, falling back to ~/.config/wallpaper
# (the same directory, reached either via the repo clone or the
# symlink install.sh sets up).

WALL_DIR="$HOME/.rice/wallpaper"
[ -d "$WALL_DIR" ] || WALL_DIR="$HOME/.config/wallpaper"
CACHE="$HOME/.cache/rice-wallpaper"
ROFI_CONF="$HOME/.config/rofi/config.rasi"

list_wallpapers() {
    find "$WALL_DIR" -maxdepth 1 -type f \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' \) 2>/dev/null | sort
}

set_wallpaper() {
    file="$1"
    [ -n "$file" ] && [ -f "$file" ] || return 1
    feh --bg-fill "$file" || return 1
    mkdir -p "$(dirname "$CACHE")"
    printf '%s\n' "$file" > "$CACHE"
}

case "$1" in
    pick)
        choice=$(list_wallpapers | rofi -dmenu -p "Wallpaper" -config "$ROFI_CONF")
        [ -n "$choice" ] && set_wallpaper "$choice"
        ;;
    next)
        current=$(cat "$CACHE" 2>/dev/null)
        list=$(list_wallpapers)
        next_file=$(printf '%s\n' "$list" | awk -v cur="$current" 'found { print; exit } $0 == cur { found = 1 }')
        [ -z "$next_file" ] && next_file=$(printf '%s\n' "$list" | head -n 1)
        set_wallpaper "$next_file"
        ;;
    *)
        echo "usage: $0 pick|next" >&2
        exit 1
        ;;
esac
