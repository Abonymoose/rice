#!/bin/sh
# rice - polybar volume module (pactl-based). No args: print status.

vol=$(pactl get-sink-volume @DEFAULT_SINK@ 2>/dev/null | awk '{for (i = 1; i <= NF; i++) if ($i ~ /%$/) { print $i; exit }}')
if [ -z "$vol" ]; then
    echo "N/A"
    exit 0
fi

muted=$(pactl get-sink-mute @DEFAULT_SINK@ 2>/dev/null | awk '{print $2}')
if [ "$muted" = "yes" ]; then
    echo "muted"
else
    echo "VOL $vol"
fi
