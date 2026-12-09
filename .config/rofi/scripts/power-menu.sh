#!/bin/sh
# Power menu - logout, restart, shutdown, suspend

choice=$(echo -e "Lock\nLogout\nRestart\nShutdown\nSuspend" | rofi -dmenu -p "Power: ")

case "$choice" in
    Lock) i3lock -c 000000 ;;
    Logout) i3-msg exit ;;
    Restart) sudo reboot ;;
    Shutdown) sudo shutdown -h now ;;
    Suspend) systemctl suspend ;;
esac
