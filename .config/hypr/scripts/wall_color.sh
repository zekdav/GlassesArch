#!/bin/bash
IMG="$1"
SCRIPTS_DIR="$(dirname "$(readlink -f "$0")")"

if [ -z "$IMG" ] || [ ! -f "$IMG" ]; then
    exit 1
fi

matugen image -t scheme-smart -m smart --source-color-index 0 "$IMG"

sleep 0.05

hyprctl reload
killall -SIGUSR2 waybar 2>/dev/null || true
swaync-client -rs 2>/dev/null || true

nice -n 19 "$SCRIPTS_DIR/sddm_blur.sh" "$IMG" &
