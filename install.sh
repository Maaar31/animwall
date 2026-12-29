#!/usr/bin/env bash
# Installs animwall into ~/.local/bin and creates a default config.
set -eu
PREFIX="${PREFIX:-$HOME/.local}"
CONF_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/animwall"
HERE="$(cd "$(dirname "$0")" && pwd)"

install -Dm755 "$HERE/bin/animwall" "$PREFIX/bin/animwall"
install -Dm755 "$HERE/bin/animwall-search" "$PREFIX/bin/animwall-search"
mkdir -p "$CONF_DIR"
if [ ! -f "$CONF_DIR/config" ]; then
  install -Dm644 "$HERE/config.example" "$CONF_DIR/config"
  echo "created $CONF_DIR/config"
else
  echo "kept existing $CONF_DIR/config"
fi
echo "installed $PREFIX/bin/animwall"

missing=()
for b in mpvpaper ffmpeg inotifywait flock; do
  command -v "$b" >/dev/null 2>&1 || missing+=("$b")
done
if [ ${#missing[@]} -gt 0 ]; then
  echo
  echo "missing: ${missing[*]}"
  echo "  Arch:          yay -S mpvpaper && sudo pacman -S ffmpeg inotify-tools util-linux"
  echo "  Debian/Ubuntu: sudo apt install mpvpaper ffmpeg inotify-tools util-linux"
  echo "  Fedora:        sudo dnf install mpvpaper ffmpeg inotify-tools util-linux"
  echo "  openSUSE:      sudo zypper install mpvpaper ffmpeg inotify-tools util-linux"
fi

opt_missing=()
for b in python3 fzf chafa mpv; do
  command -v "$b" >/dev/null 2>&1 || opt_missing+=("$b")
done
if [ ${#opt_missing[@]} -gt 0 ]; then
  echo
  echo "optional (for 'animwall search'): ${opt_missing[*]}"
fi

case ":$PATH:" in
  *":$PREFIX/bin:"*) ;;
  *) echo; echo "$PREFIX/bin is not in your PATH. fish: fish_add_path $PREFIX/bin   bash/zsh: export PATH=\"$PREFIX/bin:\$PATH\"" ;;
esac

cat <<TXT

Next:
  1. animwall doctor
  2. put videos in your video folder, then: animwall sync
  3. start the daemon from your Hyprland config using the FULL path: $PREFIX/bin/animwall watch
     (Hyprland's PATH usually lacks ~/.local/bin, see README "Setup")
  4. pick an "$(grep -o 'THUMB_PREFIX="[^"]*"' "$HERE/bin/animwall" | head -n1 | cut -d'"' -f2)*" thumbnail in Caelestia's picker (launcher, then ">wallpaper")
TXT
