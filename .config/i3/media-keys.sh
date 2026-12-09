#!/bin/sh
# rice - volume/brightness media keys, called from i3 keybinds.
# Usage: media-keys.sh volume-up|volume-down|volume-mute|brightness-up|brightness-down

notify() {
    # $1 = stack tag (fixed per category, so repeats replace in place
    # instead of stacking), $2 = title, $3 = percent (for the progress bar)
    dunstify -h "string:x-dunst-stack-tag:$1" -h "int:value:$3" "$2" "${3}%"
}

volume_popup() {
    vol=$(pactl get-sink-volume @DEFAULT_SINK@ 2>/dev/null | awk '{for(i=1;i<=NF;i++) if ($i ~ /%$/) {print $i; exit}}' | tr -d '%')
    [ -z "$vol" ] && vol=0
    muted=$(pactl get-sink-mute @DEFAULT_SINK@ 2>/dev/null | awk '{print $2}')
    if [ "$muted" = "yes" ]; then
        dunstify -h "string:x-dunst-stack-tag:ricevol" "Volume" "muted"
    else
        notify ricevol "Volume" "$vol"
    fi
}

brightness_popup() {
    command -v brightnessctl >/dev/null 2>&1 || return 0
    pct=$(brightnessctl -m 2>/dev/null | awk -F, '{print $4}' | tr -d '%')
    [ -z "$pct" ] && pct=0
    notify ricebright "Brightness" "$pct"
}

case "$1" in
    volume-up)
        pactl set-sink-volume @DEFAULT_SINK@ +5% 2>/dev/null
        pactl set-sink-mute @DEFAULT_SINK@ 0 2>/dev/null
        volume_popup
        ;;
    volume-down)
        pactl set-sink-volume @DEFAULT_SINK@ -5% 2>/dev/null
        volume_popup
        ;;
    volume-mute)
        pactl set-sink-mute @DEFAULT_SINK@ toggle 2>/dev/null
        volume_popup
        ;;
    brightness-up)
        command -v brightnessctl >/dev/null 2>&1 && brightnessctl set +5% >/dev/null 2>&1
        brightness_popup
        ;;
    brightness-down)
        command -v brightnessctl >/dev/null 2>&1 && brightnessctl set 5%- >/dev/null 2>&1
        brightness_popup
        ;;
    *)
        echo "usage: $0 volume-up|volume-down|volume-mute|brightness-up|brightness-down" >&2
        exit 1
        ;;
esac
