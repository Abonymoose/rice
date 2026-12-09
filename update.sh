#!/bin/sh
# rice update script - pull the rice repo, update the system, and pull
# any adjacent project repos, then restart i3.
#
# Usage:
#   ./update.sh            normal update
#   ./update.sh --brave    also rebuild/install brave-bin from void-packages

# Packages this rice depends on - kept in one place so the list is
# easy to edit without touching the logic below.
PACKAGES="git i3 polybar rofi picom kitty alacritty feh cava cmus lf yazi htop ncdu
fastfetch maim xclip i3lock xss-lock dunst libnotify brightnessctl
python3-pygame python3-numpy"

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

# --- 2. system packages (xbps sometimes updates itself first and
# needs a second pass to finish updating everything else) ---
run_step "system packages (xbps-install -Su)" sudo xbps-install -Su
run_step "system packages (xbps-install -Su, second pass)" sudo xbps-install -Su

# --- 3. install any package from $PACKAGES that isn't installed yet,
# one at a time so one bad/unavailable name can't block the rest ---
install_packages() {
    ok=1
    missing=0
    for pkg in $PACKAGES; do
        if xbps-query "$pkg" >/dev/null 2>&1; then
            continue
        fi
        missing=1
        echo "-- installing: $pkg --"
        if ! sudo xbps-install -y "$pkg"; then
            echo "FAILED: package $pkg"
            ok=0
        fi
    done
    [ "$missing" -eq 0 ] && echo "all packages present"
    [ "$ok" -eq 1 ]
}
run_step "packages" install_packages

# --- 4. ensure racing-game is cloned under ~/games, then pull every
# git repo directly under ~/games ---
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

# --- 5. music-maker-cli ---
if [ -d ~/music-maker-cli ]; then
    run_step "~/music-maker-cli" git -C ~/music-maker-cli pull
else
    printf '\n== ~/music-maker-cli ==\nskipped: ~/music-maker-cli does not exist\n'
fi

# --- 6. brave-bin, only with --brave and only if the srcpkgs template exists ---
update_brave() {
    git -C ~/void-packages pull
    git -C ~/void-packages/srcpkgs/brave-bin pull
    (cd ~/void-packages && ./xbps-src pkg brave-bin && sudo xbps-install --repository hostdir/binpkgs brave-bin)
}
if [ "$1" = "--brave" ]; then
    if [ -d ~/void-packages/srcpkgs/brave-bin ]; then
        run_step "brave-bin (void-packages)" update_brave
    else
        printf '\n== brave-bin (void-packages) ==\nskipped: ~/void-packages/srcpkgs/brave-bin does not exist\n'
    fi
fi

# --- 7. restart i3 to pick everything up ---
run_step "i3 restart" i3-msg restart
