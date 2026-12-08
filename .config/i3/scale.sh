#!/bin/sh
# rice - HiDPI autodetection and scaling
#
# This USB boots both a 2011 MacBook (low-res, 96 DPI) and a 4K desktop.
# Detect the active output's horizontal resolution at login and only
# scale up when it's actually 4K; everything stays at 1x otherwise.
# Nothing here is hardcoded to a scaled pixel value - every number is
# derived from SCALE so the base (96 DPI) numbers stay the single
# source of truth.

# DPI to use when a 4K (>=2560px wide) output is detected.
# 192 = exact 2x. If that renders too large on your panel, 144 (1.5x)
# is the next value to try.
DPI_HIDPI=192
DPI_NORMAL=96

WIDTH=$(xrandr --current 2>/dev/null | awk '/\*/{split($1,a,"x"); print a[1]; exit}')
WIDTH=${WIDTH:-0}

if [ "$WIDTH" -ge 2560 ] 2>/dev/null; then
    DPI=$DPI_HIDPI
else
    DPI=$DPI_NORMAL
fi

# SCALE as a float, e.g. 2.0 at 192 DPI, 1.0 at 96 DPI.
SCALE=$(awk -v dpi="$DPI" 'BEGIN { printf "%.6f", dpi / 96 }')

# Round a base value scaled by SCALE to the nearest integer.
scale_round() {
    awk -v base="$1" -v scale="$SCALE" 'BEGIN { printf "%.0f", base * scale }'
}

CURSOR_SIZE=$(scale_round 24)
BAR_HEIGHT=$(scale_round 28)
BAR_OFFSET=$(scale_round 8)
BAR_RADIUS=$(scale_round 8)
BAR_FONTPX=$(scale_round 11)
BAR_MARGIN=$(scale_round 16)
GAPS_INNER=$(scale_round 8)

# --- X resources: DPI, cursor size, and polybar's scaled geometry ---
# polybar reads rice.bar.* back out via ${xrdb:key:default}, so these
# must be merged before polybar starts.
xrdb -merge - <<EOF
Xft.dpi: $DPI
Xcursor.size: $CURSOR_SIZE
rice.bar.height: $BAR_HEIGHT
rice.bar.offset: $BAR_OFFSET
rice.bar.radius: $BAR_RADIUS
rice.bar.fontpx: $BAR_FONTPX
rice.bar.margin: $BAR_MARGIN
rice.bar.width: 100%:-$BAR_MARGIN
rice.bar.font0: monospace:pixelsize=$BAR_FONTPX;2
rice.bar.font1: Noto Sans Mono:pixelsize=$BAR_FONTPX;2
EOF

# --- i3 gaps ---
i3-msg "gaps inner all set $GAPS_INNER" >/dev/null 2>&1

# --- badwolf: it's a dwm-style browser with no runtime config file and
# no zoom/DPI flag of its own (confirmed against its docs/man page) -
# only generic GTK3 env vars reach it, since it's WebKit2GTK-based.
# GDK_SCALE must be a whole number (GTK3 requirement) and pixel-doubles
# the UI, so it's left at 1; GDK_DPI_SCALE scales fonts/web content only,
# matching how the rest of this rice scales via DPI rather than integer
# pixel-doubling. The $mod+Shift+f keybind sources this before exec'ing
# badwolf. Unverified against a real badwolf binary - see README. ---
cat > ~/.config/i3/scale-env.sh << EOF
export GDK_SCALE=1
export GDK_DPI_SCALE=$SCALE
EOF

# --- rofi: px values don't follow DPI on their own, so write a small
# override file that config.rasi @imports. ---
mkdir -p ~/.config/rofi
cat > ~/.config/rofi/scale.rasi << EOF
window {
    border-radius: $(scale_round 8)px;
    padding: $(scale_round 10)px;
}
mainbox {
    spacing: $(scale_round 10)px;
}
inputbar {
    padding: $(scale_round 8)px;
    border-radius: $(scale_round 8)px;
}
listview {
    spacing: $(scale_round 4)px;
}
element {
    padding: $(scale_round 6)px;
    border-radius: $(scale_round 8)px;
}
EOF

# --- polybar ---
killall -q polybar
polybar main &

# --- picom: scale corner-radius / shadow-radius / shadow-offset-x/-y
# from the checked-in config into a generated copy; everything else
# (backend, vsync, shadow/fading toggles, etc.) passes through as-is. ---
PICOM_SRC="$HOME/.config/picom/picom.conf"
PICOM_OUT=/tmp/picom-scaled.conf

awk -v scale="$SCALE" '
    function round(n) { return int(n * scale + (n < 0 ? -0.5 : 0.5)) }
    {
        line = $0
        if (match(line, /(corner-radius|shadow-radius|shadow-offset-x|shadow-offset-y)[ \t]*=[ \t]*-?[0-9]+(\.[0-9]+)?/)) {
            matched = substr(line, RSTART, RLENGTH)
            key = matched
            sub(/[ \t]*=.*/, "", key)
            val = matched
            sub(/^[^=]*=[ \t]*/, "", val)
            new = round(val)
            line = substr(line, 1, RSTART - 1) key " = " new substr(line, RSTART + RLENGTH)
        }
        # corner-radius-rules entries, e.g. "15:class_g = ..."
        # Walk left-to-right, consuming each match, so an already-scaled
        # number is never re-matched and re-scaled (which would never
        # converge).
        result = ""
        rest = line
        while (match(rest, /"[0-9]+:/)) {
            pre = substr(rest, 1, RSTART - 1)
            n = substr(rest, RSTART + 1, RLENGTH - 2)
            newn = round(n)
            result = result pre "\"" newn ":"
            rest = substr(rest, RSTART + RLENGTH)
        }
        line = result rest
        print line
    }
' "$PICOM_SRC" > "$PICOM_OUT"

killall -q picom
sleep 0.5
picom -b --config "$PICOM_OUT" &
