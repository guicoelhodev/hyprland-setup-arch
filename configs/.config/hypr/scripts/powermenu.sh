#!/usr/bin/env bash
set -euo pipefail

options="󰐥  Shutdown\n󰜉  Reboot\n󰤄  Suspend"

chosen="$(printf "%b" "$options" | rofi -dmenu -i -theme-str 'window { width: 240px; } mainbox { children: [listview]; } listview { lines: 3; }')"

case "${chosen:-}" in
    *"Shutdown")
        hyprshutdown -t "Shutting down..." --post-cmd "systemctl poweroff"
        ;;
    *"Reboot")
        hyprshutdown -t "Rebooting..." --post-cmd "systemctl reboot"
        ;;
    *"Suspend")
        systemctl suspend
        ;;
esac
