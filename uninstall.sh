#!/usr/bin/env bash
set -eu
PREFIX="${PREFIX:-$HOME/.local}"
"$PREFIX/bin/animwall" stop 2>/dev/null || true
pkill -f 'animwall watch' 2>/dev/null || true
rm -f "$PREFIX/bin/animwall" "$PREFIX/bin/animwall-search"
echo "removed $PREFIX/bin/animwall and $PREFIX/bin/animwall-search"
echo "kept your config (${XDG_CONFIG_HOME:-$HOME/.config}/animwall), cache (${XDG_CACHE_HOME:-$HOME/.cache}/animwall), and thumbnails; delete them by hand if you want."
echo "Remember to remove 'animwall watch' from your Hyprland config."
