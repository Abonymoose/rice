# rice

A minimal, unified dark grey/black desktop setup for **i3** on **Void Linux** —
i3, kitty, Polybar, Rofi, and Picom sharing one palette (`#000000` /
`#1a1a1a` / `#2a2a2a` / `#cccccc`), plus a small set of TUI tools bound
directly into i3.

## Features

- **i3** — Mod4 (Super) modifier, arrow-key navigation, 5 workspaces, 8px
  inner gaps, no i3bar (Polybar replaces it)
- **kitty** — the default terminal: GPU-accelerated, semi-transparent
  (0.85 opacity), themed to the rice palette. Needs working OpenGL 3.3
  drivers — see [Terminal: kitty vs Alacritty](#terminal-kitty-vs-alacritty)
  if it won't start
- **Alacritty** — kept installed as the fallback terminal
  (`$mod+Shift+Return`) for machines where kitty won't start
- **Polybar** — workspaces / clock / battery / volume, rounded corners,
  semi-transparent background
- **Rofi** — app launcher (`drun`) styled to match the rest of the rice,
  reused as the engine for the Bluetooth, volume, and power menus
- **Picom** — lightweight compositor: rounded corners only, no
  shadow/fade/blur, tuned for older/integrated GPUs
- **cava** — terminal audio visualizer, reads from the default PulseAudio
  sink's monitor (works with cmus or any other player)
- **cmus** — terminal music player, themed to match the rice palette
- **yazi** — the default terminal file manager (`$mod+e`); **lf** is kept
  installed as a lighter fallback, not currently bound to a key
- **Firefox** — web browsing, also handles image/video viewing
- **badwolf** — minimal WebKit2GTK browser as a second, lighter option.
  It's dwm-style (compile-time config, no runtime config file of its
  own), so it has no theming/zoom setting to speak of
- **Power menu** — logout / restart / shutdown / suspend via Rofi
- **Bluetooth & volume menus** — scan/connect/disconnect/power and 0-100
  volume control via Rofi, also discoverable through your app launcher
- **htop**, **ncdu** — system monitor and disk usage, in kitty

## Keybinds

All bindings use `$mod` = **Mod4** (Super key) unless noted otherwise.

| Keybind | Action |
|---|---|
| `$mod+Return` | Open kitty |
| `$mod+Shift+Return` | Open Alacritty (fallback terminal) |
| `$mod+space` | Rofi app launcher (`drun`) |
| `$mod+e` | Open yazi (file manager) in kitty |
| `$mod+b` | Open Firefox |
| `$mod+Shift+f` | Open badwolf (minimal browser) |
| `$mod+n` | Open cmus (music player) in kitty |
| `$mod+a` | Open cava (audio visualizer) in kitty |
| `$mod+d` | Open ncdu (disk usage) in kitty |
| `Control+Shift+Escape` | Open htop (system monitor) in kitty |
| `$mod+Shift+b` | Bluetooth menu (scan/connect/disconnect/power) |
| `$mod+Shift+v` | Volume menu (set 0-100) |
| `$mod+Shift+p` | Power menu (logout/restart/shutdown/suspend) |
| `$mod+w` | Kill focused window |
| `$mod+Left/Down/Up/Right` | Move focus |
| `$mod+Shift+Left/Down/Up/Right` | Move focused window |
| `$mod+1..5` | Switch to workspace 1-5 |
| `$mod+Shift+1..5` | Move focused container to workspace 1-5 |
| `$mod+h` | Split horizontal |
| `$mod+v` | Split vertical |
| `$mod+f` | Toggle fullscreen |
| `$mod+Shift+space` | Toggle floating |
| `$mod+Shift+c` | Reload i3 config |
| `$mod+Shift+r` | Restart i3 in place |
| `$mod+q` | Exit i3 (with confirmation prompt) |

## Installation

```sh
# 1. Clone the repo
git clone https://github.com/Abonymoose/rice.git ~/.rice

# 2. Back up any existing configs that would be overwritten
mkdir -p ~/.config-backup
for f in i3 alacritty kitty polybar rofi picom cava; do
  [ -e ~/.config/"$f" ] && mv ~/.config/"$f" ~/.config-backup/
done

# 3. Symlink configs into place
mkdir -p ~/.config ~/.local/share/applications
ln -s ~/.rice/.config/i3          ~/.config/i3
ln -s ~/.rice/.config/alacritty   ~/.config/alacritty
ln -s ~/.rice/.config/kitty       ~/.config/kitty
ln -s ~/.rice/.config/polybar     ~/.config/polybar
ln -s ~/.rice/.config/rofi        ~/.config/rofi
ln -s ~/.rice/.config/picom       ~/.config/picom
ln -s ~/.rice/.config/cava        ~/.config/cava
ln -s ~/.rice/.local/share/applications/bluetooth-manager.desktop \
      ~/.local/share/applications/bluetooth-manager.desktop
ln -s ~/.rice/.local/share/applications/volume-manager.desktop \
      ~/.local/share/applications/volume-manager.desktop

# 4. Wallpaper
mkdir -p ~/.config/wallpaper
ln -s ~/.rice/wallpaper/creation-of-adam.png ~/.config/wallpaper/creation-of-adam.png

# 5. Make scripts executable
chmod +x ~/.rice/.config/rofi/scripts/*.sh

# 6. Install dependencies (see below), then start i3
```

## Updating

```sh
./update.sh            # pull the rice repo, update packages, restart i3
./update.sh --brave    # the above, plus rebuild/install brave-bin
                        # from ~/void-packages (only if that srcpkgs
                        # template exists there)
```

`update.sh` pulls `~/.rice`, runs `xbps-install -Su`, pulls every git
repo directly under `~/games` and `~/music-maker-cli` if present,
optionally rebuilds `brave-bin`, and finishes with `i3-msg restart`. If
one step fails it prints which step and keeps going with the rest,
rather than stopping the whole update.

## Games

- **Racing game** — dependencies: `sudo xbps-install python3-pygame
  python3-numpy` (via xbps, not pip). Cloning and updating
  `~/games/racing-game` happens automatically through `./update.sh` (see
  [Updating](#updating)) — no manual clone step. Run it with:

  ```sh
  cd ~/games/racing-game && python3 racing.py
  ```

- **Xbox controller** — a wired USB (data cable) controller works out
  of the box via the `xpad` driver.

  ```sh
  ls /dev/input/js*                      # check it's detected
  sudo modprobe xpad                     # if nothing shows up
  sudo usermod -aG input $USER           # if you get permission denied,
                                          # then log out and back in
  sudo xbps-install joystick && jstest /dev/input/js0   # test it
  ```

  Wireless/Bluetooth controllers are not set up.

## Dependencies

Install via `xbps-install` on Void Linux:

```sh
sudo xbps-install -S \
  i3 alacritty kitty polybar rofi picom feh \
  cava cmus lf yazi firefox badwolf \
  htop ncdu \
  pulseaudio bluez \
  xdotool i3-nagbar

# Optional: extra tools yazi's preview/search features can use
sudo xbps-install -S ffmpeg 7zip jq poppler fd ripgrep fzf zoxide resvg ImageMagick
```

| Package | Used for |
|---|---|
| `i3` | Window manager |
| `kitty` | Default terminal emulator |
| `alacritty` | Fallback terminal emulator (`$mod+Shift+Return`) |
| `polybar` | Status bar |
| `rofi` | App launcher, Bluetooth/volume/power menus |
| `picom` | Compositor (rounded corners) |
| `feh` | Wallpaper |
| `cava` | Audio visualizer |
| `cmus` | Music player |
| `yazi` | Default file manager (`$mod+e`) |
| `lf` | Fallback file manager, not currently bound to a key |
| `firefox` | Web browser / media viewer |
| `badwolf` | Minimal second browser (`$mod+Shift+f`) |
| `htop` | System monitor |
| `ncdu` | Disk usage analyzer |
| `pulseaudio` | Audio backend (`pactl`, used by the volume menu and cava) |
| `bluez` | Bluetooth backend (`bluetoothctl`, used by the Bluetooth menu) |

`i3-nagbar` ships with `i3` and is used for the exit confirmation prompt.
`ffmpeg`, `7zip`, `jq`, `poppler`, `fd`, `ripgrep`, `fzf`, `zoxide`,
`resvg`, and `ImageMagick` are optional — yazi can use them for media
previews, archive handling, and fuzzy search/navigation, but nothing
else in this rice depends on them.

### Terminal: kitty vs Alacritty

kitty is the default terminal everywhere (`$mod+Return`, and every
`kitty <program>` keybind), but it's a GPU-accelerated terminal that
needs a working **OpenGL 3.3** driver to start at all. On hardware
where that isn't available — the 2011 MacBook this USB also boots on
is the known case — kitty may simply fail to launch. Alacritty stays
installed specifically as that fallback: **`$mod+Shift+Return`** always
opens Alacritty, independent of whether kitty works.

## Configuration files

```
.config/i3/config                          i3 window manager config
.config/kitty/kitty.conf                   Default terminal emulator config
.config/alacritty/alacritty.toml           Fallback terminal emulator config
.config/polybar/config.ini                 Status bar config
.config/rofi/config.rasi                   App launcher theme
.config/rofi/scripts/bluetooth-menu.sh     Bluetooth Rofi menu
.config/rofi/scripts/volume-menu.sh        Volume Rofi menu
.config/rofi/scripts/power-menu.sh         Power (logout/restart/shutdown/suspend) Rofi menu
.config/picom/picom.conf                   Compositor config
.config/cava/config                        Audio visualizer config
.local/share/applications/
  bluetooth-manager.desktop                Launcher entry for the Bluetooth menu
  volume-manager.desktop                   Launcher entry for the volume menu
wallpaper/creation-of-adam.png             Desktop wallpaper
```

## License

MIT — see below.

```
MIT License

Copyright (c) 2025 Abonymoose

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```
