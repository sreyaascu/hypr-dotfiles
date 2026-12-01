#!/usr/bin/env bash

OPTIONS="  Lock\n  Suspend\n  Logout\n  Reboot\n  Shutdown"

CHOICE=$(printf "%b" "$OPTIONS" | rofi -dmenu -i -theme ~/.config/rofi/power.rasi)

case "$CHOICE" in
    *"Lock")
        sleep 0.2
        if command -v hyprlock >/dev/null 2>&1; then
            hyprlock
        else
            loginctl lock-session
        fi
        ;;
    *"Suspend")
        sleep 0.2
        systemctl suspend
        ;;
    *"Logout")
        hyprctl dispatch exit
        ;;
    *"Reboot")
        systemctl reboot
        ;;
    *"Shutdown")
        systemctl poweroff
        ;;
esac
