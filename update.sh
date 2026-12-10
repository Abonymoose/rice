#!/bin/sh
# rice update script - fast by default: pulls the rice repo, fixes
# scripts/symlinks, installs any missing packages, sets up autologin,
# pulls adjacent project repos, and restarts i3. Does NOT upgrade the
# whole system unless --full is given - see --help.
#
# Usage:
#   ./update.sh            fast update (no system upgrade)
#   ./update.sh --full     also run a full system upgrade
#                           (sudo xbps-install -Su, twice)
#   ./update.sh --brave    also rebuild/install brave-bin from void-packages
#   (--full and --brave can be combined, in either order)

FULL=0
BRAVE=0
for arg in "$@"; do
    case "$arg" in
        --help|-h)
            cat <<'EOF'
Usage: ./update.sh [--full] [--brave]

  (no flags)   Fast update: pulls the rice repo, fixes scripts and
               config symlinks, installs any missing packages, sets
               up autologin, pulls ~/games and ~/music-maker-cli if
               present, restarts i3. Does NOT upgrade the system.
  --full       Also run a full system upgrade (sudo xbps-install -Su,
               twice - xbps sometimes updates itself first and needs
               a second pass). Run this once in a while; the default
               run never does it.
  --brave      Also rebuild/install brave-bin from ~/void-packages
               (only if that srcpkgs template exists there).
EOF
            exit 0
            ;;
        --full) FULL=1 ;;
        --brave) BRAVE=1 ;;
    esac
done

# Packages this rice depends on - kept in one place so the list is
# easy to edit without touching the logic below.
PACKAGES="git i3 polybar rofi picom kitty alacritty feh cava cmus lf yazi htop ncdu
fastfetch maim xclip i3lock xss-lock dunst libnotify brightnessctl
python3-pygame python3-numpy"

# Autologin setup - overridable so this can be tested against temp
# directories instead of the real system.
SV_DIR=${SV_DIR:-/etc/sv}
SERVICE_DIR=${SERVICE_DIR:-/var/service}
AUTOLOGIN_USER=$(id -un)

# Run one update step; on failure, say which step failed and keep going
# with the rest (no set -e: an unrelated project repo being broken
# should never stop the system update or the rice pull).
run_step() {
    name="$1"
    shift
    printf '\n== %s ==\n' "$name"
    if ! "$@"; then
        echo "FAILED: $name"
    fi
}

# --- 1. rice repo itself ---
update_rice() {
    cd ~/.rice || return 1
    git pull origin main
}
run_step "rice repo (~/.rice)" update_rice

# --- 2. scripts and links, first and fast: make sure every *.sh in
# the repo is executable, and that the config symlinks exist, before
# anything slower runs. Never overwrites a real file/directory that
# happens to already be sitting where a symlink should go. ---
fix_scripts_and_links() {
    changed=0
    cd ~/.rice || return 1

    for f in $(find . -name '*.sh' -not -path './.git/*' | sort); do
        if [ ! -x "$f" ]; then
            chmod +x "$f"
            echo "fixed: $f is now executable"
            changed=1
        fi
    done

    link() {
        src="$1"
        dest="$2"
        if [ -e "$dest" ] && [ ! -L "$dest" ]; then
            echo "skipped: $dest exists and isn't a symlink - leaving it alone"
            return 0
        fi
        if [ -L "$dest" ] && [ "$(readlink -f "$dest" 2>/dev/null)" = "$(readlink -f "$src" 2>/dev/null)" ]; then
            return 0
        fi
        mkdir -p "$(dirname "$dest")"
        ln -sfn "$src" "$dest"
        echo "fixed: linked $dest -> $src"
        changed=1
    }

    link ~/.rice/.config/i3 ~/.config/i3
    link ~/.rice/.config/polybar ~/.config/polybar
    link ~/.rice/.config/rofi ~/.config/rofi
    link ~/.rice/.config/picom ~/.config/picom
    link ~/.rice/.config/kitty ~/.config/kitty
    link ~/.rice/.config/cava ~/.config/cava
    link ~/.rice/.config/dunst ~/.config/dunst
    link ~/.rice/.config/fastfetch ~/.config/fastfetch
    link ~/.rice/wallpaper ~/.config/wallpaper

    [ "$changed" -eq 0 ] && echo "scripts and links already OK"
    return 0
}
run_step "scripts and links" fix_scripts_and_links

# --- 3. system packages: --full runs a real upgrade first; either
# way, install any package from $PACKAGES that isn't installed yet,
# one at a time so one bad/unavailable name can't block the rest ---
if [ "$FULL" -eq 1 ]; then
    run_step "system packages (xbps-install -Su)" sudo xbps-install -Su
    run_step "system packages (xbps-install -Su, second pass)" sudo xbps-install -Su
fi

install_packages() {
    missing=""
    for pkg in $PACKAGES; do
        xbps-query "$pkg" >/dev/null 2>&1 || missing="$missing $pkg"
    done

    if [ -z "$missing" ]; then
        echo "all packages present"
        return 0
    fi

    # One index sync (not an upgrade) before installing anything.
    sudo xbps-install -S

    ok=1
    for pkg in $missing; do
        echo "-- installing: $pkg --"
        if ! sudo xbps-install -y "$pkg"; then
            echo "FAILED: package $pkg"
            ok=0
        fi
    done
    [ "$ok" -eq 1 ]
}
run_step "packages" install_packages

# --- 4. console autologin on tty1 + auto-start X. Idempotent and
# never disables the original tty1 getty until the replacement is
# verified, so a bad run can't lock anyone out. ---
setup_autologin() {
    if [ ! -d "$SV_DIR/agetty-tty1" ]; then
        echo "skipped: $SV_DIR/agetty-tty1 not found (not Void/runit)"
        return 0
    fi
    if [ "$AUTOLOGIN_USER" = "root" ]; then
        echo "skipped: running as root"
        return 0
    fi

    autologin_dir="$SV_DIR/agetty-autologin-tty1"
    changed=0
    ok=1

    if [ ! -d "$autologin_dir" ]; then
        if ! sudo cp -R "$SV_DIR/agetty-tty1" "$autologin_dir" || \
           ! sudo sed -i "s/--noclear/--autologin $AUTOLOGIN_USER --noclear/" "$autologin_dir/conf"; then
            echo "FAILED: autologin"
            return 1
        fi
        changed=1
    fi

    if ! grep -qF -- "--autologin $AUTOLOGIN_USER" "$autologin_dir/conf" 2>/dev/null; then
        echo "FAILED: autologin"
        return 1
    fi

    if [ ! -e "$SERVICE_DIR/agetty-autologin-tty1" ]; then
        if sudo ln -s "$autologin_dir" "$SERVICE_DIR/"; then
            changed=1
        else
            echo "FAILED: autologin"
            ok=0
        fi
    fi

    if [ "$ok" -eq 1 ] && [ ! -e "$SV_DIR/agetty-tty1/down" ]; then
        if sudo touch "$SV_DIR/agetty-tty1/down"; then
            changed=1
        else
            echo "FAILED: autologin"
            ok=0
        fi
    fi

    bash_profile="$HOME/.bash_profile"
    startx_line='[ -z "$DISPLAY" ] && [ "$(tty)" = /dev/tty1 ] && startx'
    touch "$bash_profile" 2>/dev/null
    if ! grep -qF -- "$startx_line" "$bash_profile" 2>/dev/null; then
        printf '%s\n' "$startx_line" >> "$bash_profile"
        changed=1
    fi

    if [ "$changed" -eq 1 ]; then
        echo "Autologin is set. It takes effect after a reboot."
    else
        echo "autologin already set up"
    fi

    [ "$ok" -eq 1 ]
}
run_step "Autologin" setup_autologin

# --- 5. ensure racing-game is cloned under ~/games, then pull every
# git repo directly under ~/games, and ~/music-maker-cli if present ---
clone_racing_game() {
    mkdir -p ~/games && git clone https://github.com/Abonymoose/racing-game ~/games/racing-game
}
if [ ! -d ~/games/racing-game ]; then
    run_step "clone ~/games/racing-game" clone_racing_game
fi

update_games() {
    ok=1
    for d in ~/games/*/; do
        [ -d "$d/.git" ] || continue
        echo "-- games: $d --"
        if ! git -C "$d" pull; then
            echo "FAILED: games repo $d"
            ok=0
        fi
    done
    [ "$ok" -eq 1 ]
}
if [ -d ~/games ]; then
    run_step "~/games repos" update_games
else
    printf '\n== ~/games repos ==\nskipped: ~/games does not exist\n'
fi

if [ -d ~/music-maker-cli ]; then
    run_step "~/music-maker-cli" git -C ~/music-maker-cli pull
else
    printf '\n== ~/music-maker-cli ==\nskipped: ~/music-maker-cli does not exist\n'
fi

# --- brave-bin, only with --brave and only if the srcpkgs template exists ---
update_brave() {
    git -C ~/void-packages pull
    git -C ~/void-packages/srcpkgs/brave-bin pull
    (cd ~/void-packages && ./xbps-src pkg brave-bin && sudo xbps-install --repository hostdir/binpkgs brave-bin)
}
if [ "$BRAVE" -eq 1 ]; then
    if [ -d ~/void-packages/srcpkgs/brave-bin ]; then
        run_step "brave-bin (void-packages)" update_brave
    else
        printf '\n== brave-bin (void-packages) ==\nskipped: ~/void-packages/srcpkgs/brave-bin does not exist\n'
    fi
fi

# --- 6. restart i3 to pick everything up ---
run_step "i3 restart" i3-msg restart
