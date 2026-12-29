<div align="center">

# animwall

**Animated video wallpapers for Linux desktops** — powered by [mpvpaper](https://github.com/GhostNaN/mpvpaper), with built-in online search and automatic transition prep.

Works with **Caelestia**, **Wayland** (`swww`, `awww`, `hyprpaper`, `swaybg`), **GNOME**, **KDE Plasma**, **XFCE**, and **X11** (`feh`, `xwallpaper`).

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Linux](https://img.shields.io/badge/Platform-Linux%20(Wayland%20%26%20X11)-informational)](#requirements)

![demo](demo.gif)

</div>

> Unofficial project. Not affiliated with Caelestia.

## Features

- **Multi-desktop & multi-distro** — auto-detects your wallpaper backend (`caelestia`, `awww`/`swww`, `hyprpaper`, `swaybg`, `gnome`, `kde`, `xfce`, `feh`, `xwallpaper`, or standalone `mpvpaper`)
- **Smart auto-pause** — freezes decoding (`SIGSTOP`/`SIGCONT`) on battery or when a fullscreen window is active (Hyprland, Sway, Niri, X11)
- **Built-in online search** — `animwall search` queries 5 providers (MotionBGs, DesktopHut, Mixkit, Pexels, Pixabay) with live `chafa` thumbnails and `mpv` preview
- **`wallfx` transition automation** — automatically rebuilds contouring maps (`wallfx perfil`) whenever new wallpapers or video thumbnails are added
- **Zero-fork Caelestia integration** — generates `anim-*.png` thumbnails so Caelestia's picker and dynamic colour scheme work out of the box
- **Multi-monitor & lightweight daemon** — `animwall watch -d` with single-instance `flock`, `SIGHUP` protection, and clean shutdown

## How it works

1. For every video in `VIDEO_DIR`, `animwall` extracts a full-resolution frame (`anim-<name>.png`) into `WALL_DIR`.
2. Your desktop picker (such as Caelestia's `>wallpaper`) or `animwall set` selects that thumbnail as the static wallpaper.
3. The `animwall watch` daemon sees the wallpaper change via `inotifywait` and launches `mpvpaper` over the background layer. Switching back to any static image stops the video cleanly.

## Requirements

- **Core**: `mpvpaper`, `ffmpeg`, `inotify-tools`, `util-linux` (`flock`)
- **Online search** *(optional)*: `python3`, `fzf`, `chafa`, `mpv`

```sh
# Arch Linux
yay -S mpvpaper && sudo pacman -S ffmpeg inotify-tools util-linux

# Debian / Ubuntu
sudo apt install mpvpaper ffmpeg inotify-tools util-linux

# Fedora
sudo dnf install mpvpaper ffmpeg inotify-tools util-linux

# openSUSE
sudo zypper install mpvpaper ffmpeg inotify-tools util-linux
```

<details>
<summary>Optional packages for <code>animwall search</code></summary>

```sh
# Arch
sudo pacman -S python fzf chafa mpv

# Debian / Ubuntu
sudo apt install python3 fzf chafa mpv

# Fedora
sudo dnf install python3 fzf chafa mpv

# openSUSE
sudo zypper install python3 fzf chafa mpv
```

</details>

## Install

```sh
git clone https://github.com/Maaar31/animwall.git animwall && cd animwall
./install.sh
animwall doctor
```

`install.sh` installs `animwall` and `animwall-search` into `~/.local/bin` and creates `~/.config/animwall/config`. Make sure `~/.local/bin` is in your `PATH`.

## Setup

**1. Put videos in `VIDEO_DIR`** (default: `~/Pictures/Wallpapers/anim`), then generate thumbnails:

```sh
animwall sync
```

*(With Caelestia, `WALL_DIR` is auto-detected from `paths.wallpaperDir` in `~/.config/caelestia/shell.json`.)*

**2. Start the daemon**

From a terminal (survives closing the terminal):

```sh
animwall watch -d
```

Or autostart in Hyprland (`~/.config/caelestia/hypr-user.lua` or `hyprland.conf`) using the **full path** (Hyprland's `PATH` usually lacks `~/.local/bin`):

```lua
hl.on("hyprland.start", function()
  hl.exec_cmd("/home/YOU/.local/bin/animwall watch")
end)

hl.bind("SUPER + SHIFT + B", hl.dsp.exec_cmd("/home/YOU/.local/bin/animwall toggle"))
```

```ini
exec-once = /home/YOU/.local/bin/animwall watch
bind = SUPER SHIFT, B, exec, /home/YOU/.local/bin/animwall toggle
```

## Usage

```
animwall sync [--prune]   make thumbnails for new videos (--prune removes orphan ones)
animwall rebuild          rebuild wallfx transition maps for the whole wallpaper folder
animwall set <video>      select a video and play it
animwall search <words>   find a wallpaper online, preview it, apply it
animwall random           select a random video
animwall watch [-d]       daemon (-d detaches to background)
animwall apply            one-shot sync of the player with the current wallpaper
animwall toggle           stop or resume the video (thumbnail stays as static wallpaper)
animwall stop             stop the video
animwall status           show what is playing and pause state
animwall doctor           check dependencies, backend, paths, and detection
```

## Online search

Pure Python stdlib — no `pip` dependencies required.

| Flag | Provider | Style | API key |
|---|---|---|---|
| `-m` | **MotionBGs** | Anime, gaming, abstract | None |
| `-d` | **DesktopHut** | Anime, gaming, sci-fi | None |
| `-x` | **Mixkit** | Nature, urban, abstract | None |
| `-p` | **Pexels** | Nature, 1080p/4K footage | Optional (`--set-key pexels`) |
| `-b` | **Pixabay** | Nature, animations, loops | Optional (`--set-key pixabay`) |

```sh
animwall search "ken kaneki"       # all active providers
animwall search -m "cyberpunk"     # MotionBGs only
animwall search -s mixkit,desktophut ocean
animwall search --set-key pexels   # or pixabay (saved with chmod 600)
```

In the picker: `enter` apply · `ctrl-d` save without applying · `ctrl-p` video preview (`mpv`) · `tab` multi-select · `ctrl-o` open source page.

## Configuration

`~/.config/animwall/config` is plain bash (every line is optional, see [`config.example`](config.example)):

| Variable | Default | Meaning |
|---|---|---|
| `BACKEND` | `auto` | `caelestia`, `awww`, `swww`, `hyprpaper`, `swaybg`, `gnome`, `kde`, `xfce`, `feh`, `xwallpaper`, `mpvpaper` |
| `WALLFX_AUTO` | `1` | auto-rebuild `wallfx` contouring maps when new wallpapers/thumbnails are added |
| `WALL_DIR` | auto-detected | folder for wallpapers and thumbnails |
| `VIDEO_DIR` | `$WALL_DIR/anim` | where your videos live |
| `OUTPUTS` | `*` | monitors that get the video, e.g. `"DP-1 HDMI-A-1"` |
| `BATTERY_PAUSE` | `1` | freeze on battery |
| `FULLSCREEN_PAUSE` | `1` | freeze when a fullscreen window is active |
| `FRAME_AT` | `2` | second used for the thumbnail |
| `LAYER` | `bottom` | mpvpaper layer (`bottom` or `background`) |
| `MPV_OPTIONS` | `no-audio loop hwdec=auto` | options passed to mpv |

## Limitations

- Pausing uses `SIGSTOP`/`SIGCONT` on `mpvpaper`: decoding and GPU/CPU usage stop, while the process stays in memory.
- Every monitor in `OUTPUTS` plays the same video.
- Two videos with the same stem but different extensions share one thumbnail name.

## Troubleshooting

- Run `animwall doctor` first.
- **Nothing plays after selecting a thumbnail**: check `pgrep -af "animwall watch"`.
- **Video hidden behind Caelestia's wallpaper**: keep `LAYER="bottom"`.
- **Daemon stops when closing terminal**: use `animwall watch -d`.
- **Works manually but not at login**: use the full path `/home/YOU/.local/bin/animwall watch` in your compositor config.

## Uninstall

```sh
./uninstall.sh
```

Then remove `animwall watch` from your compositor config if added.

## License

[MIT](LICENSE)
