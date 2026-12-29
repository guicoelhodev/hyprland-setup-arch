#!/usr/bin/env bash
set -euo pipefail

WALL_DIR="$HOME/Wallpapers"
HYPRPAPER_CONF="$HOME/.config/hypr/hyprpaper.conf"
HYPRLOCK_CONF="$HOME/.config/hypr/hyprlock.conf"

if [[ ! -d "$WALL_DIR" ]]; then
    notify-send -u critical "Wallpaper" "Pasta não encontrada: $WALL_DIR"
    exit 1
fi

mapfile -d '' -t files < <(
    find "$WALL_DIR" -maxdepth 2 -type f \
        \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' -o -iname '*.bmp' \) \
        -print0 | sort -z
)

if (( ${#files[@]} == 0 )); then
    notify-send "Wallpaper" "Nenhuma imagem encontrada em $WALL_DIR"
    exit 0
fi

declare -A path_map=()
menu_input=""
for f in "${files[@]}"; do
    rel="${f#"$WALL_DIR"/}"
    path_map["$rel"]="$f"
    menu_input+="${rel}\0icon\x1f${f}\n"
done

theme_override='
window { width: 1320px; }
listview { columns: 5; lines: 3; spacing: 12px; }
element { orientation: vertical; padding: 10px; }
element-icon { size: 190px; horizontal-align: 0.5; }
element-text { horizontal-align: 0.5; margin: 6px 0 0 0; }
'

chosen="$(
    printf "%b" "$menu_input" | rofi -dmenu -i -show-icons -p "wallpaper" \
        -me-select-entry '' -me-accept-entry MousePrimary \
        -theme-str "$theme_override"
)" || exit 0

[[ -z "$chosen" ]] && exit 0
selected="${path_map["$chosen"]:-}"
[[ -z "$selected" || ! -f "$selected" ]] && exit 1

# Persist for next login (hyprpaper v0.8+ format)
cat > "$HYPRPAPER_CONF" <<EOF
wallpaper {
    monitor =
    path = $selected
    fit_mode = cover
}
splash = false
EOF

# Keep hyprlock background in sync
if [[ -f "$HYPRLOCK_CONF" ]]; then
    sed -i "s|^[[:space:]]*path[[:space:]]*=.*|    path = $selected|" "$HYPRLOCK_CONF"
fi

# Apply live via IPC (fallback: restart hyprpaper)
if ! hyprctl hyprpaper wallpaper ",${selected},cover" >/dev/null 2>&1; then
    pkill -x hyprpaper 2>/dev/null || true
    sleep 0.2
    setsid -f hyprpaper </dev/null >/dev/null 2>&1
fi

notify-send "Wallpaper" "$chosen"
