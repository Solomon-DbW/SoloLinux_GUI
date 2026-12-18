#!/usr/bin/env bash

WALLPAPER_DIR="$HOME/.config/hypr/wallpapers"
INTERVAL=120

pkill hyprpaper 2>/dev/null || true
hyprpaper &
sleep 1

while true; do
    RANDOM_WALLPAPER=$(find "$WALLPAPER_DIR" -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) | shuf -n 1)

    if [[ -n "$RANDOM_WALLPAPER" ]]; then
        hyprctl hyprpaper preload "$RANDOM_WALLPAPER"
        hyprctl hyprpaper wallpaper "eDP-1,$RANDOM_WALLPAPER"
        printf '%s: Set wallpaper to %s\n' "$(date)" "$RANDOM_WALLPAPER" >> "$HOME/.config/hypr/wallpaper.log"

        # Recolour Quickshell from this wallpaper
        "$HOME/.config/hypr/scripts/matugen_apply.sh" "$RANDOM_WALLPAPER" || true
    fi

    sleep "$INTERVAL"
done
