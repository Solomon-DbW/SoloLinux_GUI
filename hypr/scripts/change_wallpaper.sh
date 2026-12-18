#!/usr/bin/env bash
set -euo pipefail

WALLPAPER_DIR="$HOME/.config/hypr/wallpapers"
image=$(find "$WALLPAPER_DIR" -type f \\( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \\) | shuf -n 1)
[[ -n "$image" ]] || exit 1

hyprctl hyprpaper preload "$image"
monitor=$(hyprctl monitors -j | jq -r '.[0].name')
hyprctl hyprpaper wallpaper "$monitor,$image"
"$HOME/.config/hypr/scripts/apply_matugen.sh" "$image"
