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
| `$mod+Shift+p` | Power menu (logout/restart/shutdown/suspend, now also "Lock") |
| `$mod+Shift+i` | System info splash (fastfetch) |
| `$mod+Shift+s` | Screenshot: select a region |
| `$mod+Control+s` | Screenshot: full screen |
| `$mod+Shift+x` | Lock screen |
| `$mod+grave` | Toggle the dropdown terminal |
| `$mod+Shift+w` | Wallpaper picker (Rofi) |
| `$mod+Control+w` | Cycle to the next wallpaper |
| `XF86AudioRaiseVolume` / `XF86AudioLowerVolume` / `XF86AudioMute` | Volume up/down/mute |
| `XF86MonBrightnessUp` / `XF86MonBrightnessDown` | Brightness up/down (only if `brightnessctl` is installed) |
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
./update.sh            # fast update - does NOT upgrade the system
./update.sh --full     # the above, plus a full system upgrade
                        # (xbps-install -Su, twice) - run this one in
                        # a while, since the default run never does it
./update.sh --brave    # also rebuild/install brave-bin from
                        # ~/void-packages (only if that srcpkgs
                        # template exists there); combine with --full
                        # in either order if you want both
./update.sh --help     # usage
```

**The default run does not upgrade the system.** It pulls `~/.rice`,
makes sure every script in the repo is executable and every config
symlink exists (without touching any real file/directory that happens
to already be there), installs any missing package from its own list
in `$PACKAGES` (syncing the package index once first, only if
something's actually missing - otherwise it never touches the
network), sets up console autologin (see below), pulls every git repo
directly under `~/games` and `~/music-maker-cli` if present, optionally
rebuilds `brave-bin` with `--brave`, and finishes with
`i3-msg restart`. Run `./update.sh --full` once in a while to actually
upgrade installed packages - the fast default run intentionally never
does that on its own. If one step fails it prints which step and keeps
going with the rest, rather than stopping the whole update.

### Autologin

`update.sh` also sets up console autologin on tty1 and auto-starts X
on login. This takes effect **after a reboot** — it's never applied
live, and the script never reboots anything for you. It's idempotent
(safe to re-run) and designed to never lock you out: it only disables
the original tty1 getty after verifying the autologin replacement
actually took, and if anything fails along the way it leaves the
original getty alone and reports which step failed.

If X ever gets stuck on boot, press **Ctrl+Alt+F2** to switch to tty2
and log in normally there. To undo autologin entirely:

```sh
sudo rm /var/service/agetty-autologin-tty1 /etc/sv/agetty-tty1/down
```

**Autologin means no password is asked at boot** — anyone with
physical access to the machine gets a logged-in session immediately.
The lock screen (`$mod+Shift+x`, or the 10-minute idle timeout) only
protects the session after that point, not the boot itself.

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

## New features

Static black/grey values only - no auto-scaling, nothing reads
`xrdb:rice.*`. Colors/fonts were taken from the existing `.Xresources`,
`kitty.conf`, Rofi, and Polybar config so everything matches.

- **fastfetch splash** (`$mod+Shift+i`) — opens a kitty window running
  `fastfetch` with an original ASCII logo
  (`.config/fastfetch/logo.txt`), greys/white only, a minimal module
  list (OS, kernel, WM, shell, terminal, uptime, memory), and waits for
  Enter before closing. To also show it on every new terminal, add
  this one line to `~/.bashrc` (not part of this repo - shell autorun
  lives outside it):

  ```sh
  fastfetch
  ```

- **Screenshots** (`.config/i3/screenshot.sh`, maim + xclip) —
  `$mod+Shift+s` selects a region, `$mod+Control+s` captures the full
  screen (no Print Screen key needed, since the MacBook doesn't have
  one). Saves to `~/Pictures/screenshots/<timestamp>.png`, copies the
  image to the clipboard, and shows a "Saved" notification.

- **Lock screen** (i3lock + xss-lock) — `$mod+Shift+x` locks on
  demand, a solid `#000000` screen matching the palette (no image).
  `xss-lock` also locks automatically after 10 minutes idle
  (`xset s 600 600`) and right before suspend. "Lock" is now the first
  entry in the power menu (`$mod+Shift+p`) too.

- **Notifications** (dunst) — top-right, static 1080p sizing, palette
  colors, flat with an 8px corner radius, short timeouts. Started once
  from i3 (`exec`, not `exec_always`, since it's a persistent daemon).
  Volume (`XF86AudioRaiseVolume`/`Lower`/`Mute`, via `pactl`,
  +5%/-5%/mute toggle) and brightness
  (`XF86MonBrightnessUp`/`Down`, via `brightnessctl`, **only if that
  command exists**) both show a `dunstify` popup that replaces itself
  in place rather than stacking, via one shared script,
  `.config/i3/media-keys.sh`.

- **Dropdown terminal** — a dedicated `kitty --class dropterm`
  instance, started hidden in the i3 scratchpad at login, floating,
  sized to 100% width x 40% height pinned to the top.
  `$mod+grave` toggles it in and out.

- **Wallpaper switcher**
  (`.config/rofi/scripts/wallpaper-menu.sh`) — `$mod+Shift+w` opens a
  Rofi picker over every image in `~/.rice/wallpaper` (or
  `~/.config/wallpaper` if that's the one that exists);
  `$mod+Control+w` cycles to the next one. **Not** `$mod+w` as
  originally asked — that's already bound to "kill focused window",
  so cycling uses `$mod+Control+w` instead to avoid the collision.
  Either way, the choice is set with `feh --bg-fill` and saved to
  `~/.cache/rice-wallpaper`; i3's startup line restores that saved
  choice, falling back to the original default wallpaper
  (`--bg-scale`) if the cache is missing or points at a file that no
  longer exists.

- **Polybar volume module** — replaced the old `internal/pulseaudio`
  volume module with a `pactl`-based script
  (`.config/polybar/scripts/volume.sh`): shows the volume percentage
  or "muted", scroll up/down to change volume, click to toggle mute.
  Prints `N/A` instead of erroring if there's no sink. CPU/RAM/battery
  were never part of this bar and still aren't.

Install the new dependencies with:

```sh
sudo xbps-install fastfetch maim xclip i3lock xss-lock dunst libnotify brightnessctl
```

(`install.sh` and `update.sh` already include these — this line is
for a manual/partial install.)

## Dependencies

Install via `xbps-install` on Void Linux:

```sh
sudo xbps-install -S \
  i3 alacritty kitty polybar rofi picom feh \
  cava cmus lf yazi firefox badwolf \
  htop ncdu \
  pulseaudio bluez \
  xdotool i3-nagbar \
  fastfetch maim xclip i3lock xss-lock dunst libnotify brightnessctl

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
| `fastfetch` | System info splash (`$mod+Shift+i`) |
| `maim` | Screenshot capture (`$mod+Shift+s` / `$mod+Control+s`) |
| `xclip` | Copies screenshots to the clipboard |
| `i3lock` | Screen lock (`$mod+Shift+x`, idle/suspend, power menu) |
| `xss-lock` | Triggers `i3lock` on idle timeout and before suspend |
| `dunst` | Notification daemon |
| `libnotify` | `notify-send`/`dunstify`, used by the screenshot and media-key scripts |
| `brightnessctl` | Brightness keys — optional, only used if installed |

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
.config/i3/screenshot.sh                   Screenshot helper (maim + xclip)
.config/i3/media-keys.sh                   Volume/brightness key handler (pactl + brightnessctl)
.config/kitty/kitty.conf                   Default terminal emulator config
.config/alacritty/alacritty.toml           Fallback terminal emulator config
.config/polybar/config.ini                 Status bar config
.config/polybar/scripts/volume.sh          Polybar volume module (pactl)
.config/rofi/config.rasi                   App launcher theme
.config/rofi/scripts/bluetooth-menu.sh     Bluetooth Rofi menu
.config/rofi/scripts/volume-menu.sh        Volume Rofi menu
.config/rofi/scripts/power-menu.sh         Power (logout/restart/shutdown/suspend/lock) Rofi menu
.config/rofi/scripts/wallpaper-menu.sh     Wallpaper picker/cycler Rofi script
.config/picom/picom.conf                   Compositor config
.config/cava/config                        Audio visualizer config
.config/dunst/dunstrc                      Notification daemon config
.config/fastfetch/config.jsonc             System info splash config
.config/fastfetch/logo.txt                 Original ASCII logo (Creation of Adam hands)
.local/share/applications/
  bluetooth-manager.desktop                Launcher entry for the Bluetooth menu
  volume-manager.desktop                   Launcher entry for the volume menu
wallpaper/creation-of-adam.png             Default desktop wallpaper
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
