#!/usr/bin/env bash
# Usage: matugen_apply.sh /path/to/wallpaper.png
# Generates a Material You palette from the wallpaper with matugen. The template in
# ~/.config/matugen/config.toml writes ~/.config/quickshell/matugen-colors.json,
# and Quickshell watches that file and recolours the bar by itself.
#
# Mode / scheme follow the Quickshell "Material You" settings page when they can be
# found. Override with MATUGEN_MODE=dark|light and MATUGEN_TYPE=scheme-tonal-spot etc.

wall="$1"
if [ -z "$wall" ] || [ ! -f "$wall" ]; then
    echo "matugen_apply: wallpaper not found: '$wall'" >&2
    exit 1
fi
command -v matugen >/dev/null 2>&1 || { echo "matugen_apply: matugen not installed" >&2; exit 1; }

mode="${MATUGEN_MODE:-}"
type="${MATUGEN_TYPE:-}"

# Read the settings saved by the Quickshell UI (newest file wins).
settings=$(ls -t "$HOME"/.local/state/quickshell/by-shell/*/bar-extra-settings.json 2>/dev/null | head -n1)
if [ -n "$settings" ] && command -v jq >/dev/null 2>&1; then
    [ -z "$mode" ] && mode=$(jq -r '.materialMode // empty' "$settings" | tr '[:upper:]' '[:lower:]')
    if [ -z "$type" ]; then
        scheme=$(jq -r '.materialScheme // empty' "$settings" | tr '[:upper:] ' '[:lower:]-')
        [ -n "$scheme" ] && type="scheme-$scheme"
    fi
fi
mode="${mode:-dark}"
type="${type:-scheme-tonal-spot}"

matugen image "$wall" --mode "$mode" --type "$type" --prefer saturation >/dev/null 2>&1 \
    || matugen image "$wall" --mode "$mode" --type "$type" >&2