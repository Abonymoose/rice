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
  own), so it has no theming/zoom setting to speak of; HiDPI text
  scaling is approximated via `GDK_DPI_SCALE` instead (see
  [HiDPI scaling](#hidpi-scaling))
- **Power menu** — logout / restart / shutdown / suspend via Rofi
- **Bluetooth & volume menus** — scan/connect/disconnect/power and 0-100
  volume control via Rofi, also discoverable through your app launcher
- **htop**, **ncdu** — system monitor and disk usage, in kitty
- **Automatic HiDPI scaling** — detects a 4K display at login and scales
  fonts, cursor, gaps, Polybar, Picom, and Rofi accordingly; a normal
  display is left untouched (see [HiDPI scaling](#hidpi-scaling))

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

`update.sh` pulls `~/.rice` (reverting any local edit to
`.config/rofi/scale.rasi` first, since `scale.sh` regenerates it), runs
`xbps-install -Su`, pulls every git repo directly under `~/games` and
`~/music-maker-cli` if present, optionally rebuilds `brave-bin`, and
finishes with `i3-msg restart`. If one step fails it prints which step
and keeps going with the rest, rather than stopping the whole update.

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

## HiDPI scaling

The same USB drive boots a 2011 MacBook (low-res, 96 DPI) and a 4K
desktop, so scaling has to be detected at login, not hardcoded.

**How detection works:** `~/.config/i3/scale.sh` runs on every i3
start/reload (`exec_always`, right after the `xrdb -merge` line in
`.config/i3/config`). It reads the active output's width with
`xrandr --current`, and only switches to a higher DPI when that width
is **>= 2560px**:

```sh
DPI_HIDPI=192   # 2x - the value actually used on a 4K screen
DPI_NORMAL=96   # 1x - used otherwise, including when detection fails
```

If `xrandr` can't determine a width (headless, parsing failure), it
falls back to `DPI_NORMAL` — scaling only ever turns on when a 4K
display is confirmed, never by default.

Everything scales off a single `SCALE = DPI / 96` float computed from
that detection — there are no hardcoded scaled pixel values anywhere;
every number (cursor size, gaps, bar height, corner radii, Rofi
padding, ...) is a 96-DPI base value multiplied by `SCALE` and rounded.
To change how aggressively it scales, edit `DPI_HIDPI` at the top of
`scale.sh` — **144** (1.5x) is the value to try first if 192 (2x) ends
up too large on your panel.

**What gets scaled, and how:**

- **Xft.dpi / Xcursor.size** — merged into the X resource database
  with `xrdb -merge`.
- **Polybar** — `scale.sh` also writes `rice.bar.height`,
  `rice.bar.offset`, `rice.bar.radius`, `rice.bar.width`, and
  `rice.bar.font0`/`font1` into the X resource database; `polybar/config.ini`
  reads them back with `${xrdb:key:default}`. Note: polybar only expands
  `${xrdb:...}` when it's the *entire* config value — confirmed with
  `polybar --dump=width main`, which printed the reference back
  unresolved when it was embedded inside a larger string like
  `100%:-${xrdb:...}`. That's why `rice.bar.width` and the font keys are
  stored as complete, ready-to-use strings rather than being assembled
  from smaller pieces inside `config.ini`.
- **i3 gaps** — `i3-msg "gaps inner all set <N>"`, run live (not a
  config edit, so it takes effect without a restart).
- **Picom** — `scale.sh` generates `/tmp/picom-scaled.conf` from
  `.config/picom/picom.conf`, scaling `corner-radius`,
  `shadow-radius`, `shadow-offset-x`, and `shadow-offset-y` (the
  checked-in config currently has shadows disabled, so only
  `corner-radius` actually changes), then restarts picom pointed at
  the generated file. The checked-in `picom.conf` itself is never
  modified.
- **Rofi** — rofi doesn't read `Xft.dpi` or `xrandr` on its own, so its
  pixel values (window/inputbar/element padding and border-radius,
  listview/mainbox spacing) don't scale by themselves. `scale.sh`
  writes them into `~/.config/rofi/scale.rasi`, which `config.rasi`
  `@import`s *after* its own base rules (rofi lets a later same-selector
  property win, so the import's values take over). The repo ships a
  96-DPI copy of `scale.rasi` so `config.rasi` still works standalone
  before `scale.sh` has ever run. Verified with
  `rofi -dump-theme -config ~/.config/rofi/config.rasi`: `window`,
  `inputbar`, and `element` all showed the scaled `padding`/`border-radius`
  values after `scale.sh` ran.
- **Alacritty** — no dedicated handling needed; on X11 it reads its
  scale directly from `Xft.dpi`.
- **Mouse pointer** — already covered above by `Xcursor.size`; no
  separate handling needed.
- **badwolf** — confirmed against its own docs: no runtime config file
  and no zoom/DPI flag of its own (it's a dwm-style browser, config.h
  at compile time), so there's nothing in badwolf itself to point
  `scale.sh` at. The only lever that reaches it is generic GTK3 env
  vars, since it's WebKit2GTK-based: `scale.sh` writes
  `~/.config/i3/scale-env.sh` with `GDK_SCALE=1` and
  `GDK_DPI_SCALE=$SCALE` (kept at DPI-style scaling rather than
  `GDK_SCALE`'s integer pixel-doubling, to match how everything else
  here scales), and the `$mod+Shift+f` keybind sources it before
  launching badwolf. This is **unverified against a real badwolf
  binary** — it isn't packaged for this test container (Ubuntu), only
  confirmed to exist in Void's actual repo; I could only confirm the
  env var is computed and exported correctly, not that badwolf's text
  actually renders larger because of it.

**Known gap, not fixed:** i3's own `font` directive (used for floating
window title bars and `i3-nagbar`, e.g. the `$mod+q` exit prompt) has
no runtime equivalent — confirmed live, `i3-msg "font pango:... 20"` is
rejected outright as a parse error. It only re-reads on config
reload/restart. `scale.sh` already runs on every `exec_always` reload,
so having it also trigger a reload to pick up a new font risks a
reload loop; left alone rather than risking that. In practice this
only affects floating-window title bar text and the exit-confirmation
dialog, not Polybar, Rofi, or any terminal content.

**Verified, and how:** `sh -n scale.sh` and `i3 -C` both pass clean.
The whole chain was run end-to-end under Xvfb at both 1366x768 and
3840x2160 — `scale.sh` correctly resolved to 96 DPI/no scaling on the
low-res output and 192 DPI/2x on the 4K one, with `xrdb -query`,
`polybar --dump=<key> main`, and `rofi -dump-theme` all confirming the
expected values on each run, and picom/polybar actually launching
against the generated/merged config without errors.

**Not verified:** none of this was checked on real display hardware —
only in a virtual framebuffer, which can't confirm how it actually
*looks* (whether 192 DPI reads as too large, whether the 2011 MacBook's
real output reports a width `xrandr` parses the same way here). It
hasn't been tested with more than one monitor connected (multi-monitor
behavior with mixed DPIs isn't handled — the script scales to whatever
single output `xrandr`'s `*` marks as current). Font legibility and
color accuracy weren't assessed since Xvfb has no real rendering to
compare.

## Configuration files

```
.config/i3/config                          i3 window manager config
.config/i3/scale.sh                        HiDPI autodetection/scaling (see above)
.config/kitty/kitty.conf                   Default terminal emulator config
.config/alacritty/alacritty.toml           Fallback terminal emulator config
.config/polybar/config.ini                 Status bar config
.config/rofi/config.rasi                   App launcher theme
.config/rofi/scale.rasi                    HiDPI-scaled Rofi px values (regenerated by scale.sh)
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
