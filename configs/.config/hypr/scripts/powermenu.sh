#!/usr/bin/env bash
set -euo pipefail

options="󰐥  Desligar\n󰜉  Reiniciar\n󰤄  Suspender"

chosen="$(printf "%b" "$options" | rofi -dmenu -i -theme-str 'window { width: 240px; } mainbox { children: [listview]; } listview { lines: 3; }')"

case "${chosen:-}" in
    *"Desligar")
        hyprshutdown -t "Desligando..." --post-cmd "systemctl poweroff"
        ;;
    *"Reiniciar")
        hyprshutdown -t "Reiniciando..." --post-cmd "systemctl reboot"
        ;;
    *"Suspender")
        systemctl suspend
        ;;
esac
