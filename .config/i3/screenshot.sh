#!/bin/sh
# rice - screenshot helper (maim + xclip). Usage: screenshot.sh region|full

mode="$1"
dir="$HOME/Pictures/screenshots"
mkdir -p "$dir"
file="$dir/$(date +%Y%m%d-%H%M%S).png"

case "$mode" in
    region)
        maim -s "$file"
        ;;
    full)
        maim "$file"
        ;;
    *)
        echo "usage: $0 region|full" >&2
        exit 1
        ;;
esac

# maim exits 0 even if the user cancelled a region select (no file written,
# or a zero-byte one) - only copy/notify if we actually got an image.
if [ -s "$file" ]; then
    xclip -selection clipboard -t image/png -i "$file"
    notify-send "Screenshot" "Saved to $file"
else
    rm -f "$file"
fi
