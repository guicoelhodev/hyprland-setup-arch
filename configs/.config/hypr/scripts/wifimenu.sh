#!/usr/bin/env bash
set -euo pipefail

rofi_cmd=(rofi -dmenu -i -p "wifi" -theme-str 'window { width: 420px; } listview { lines: 10; }')

if [[ "$(nmcli radio wifi)" != "enabled" ]]; then
    chosen="$(printf "󰤨  Enable Wi-Fi\n" | "${rofi_cmd[@]}")" || exit 0
    if [[ "$chosen" == *"Enable Wi-Fi"* ]]; then
        nmcli radio wifi on
        notify-send "Wi-Fi" "Wi-Fi enabled"
    fi
    exit 0
fi

# Parse nmcli terse output cleanly (handling escaped colons in SSIDs)
# Outputs lines: LABEL<TAB>SSID<TAB>SECURITY
list_networks() {
    python3 - <<'PY'
import subprocess, re

def split_terse(line):
    return [p.replace(r'\:', ':').replace(r'\\', '\\') for p in re.split(r'(?<!\\):', line)]

def sig_icon(sig):
    if sig >= 80: return "󰤨"
    if sig >= 60: return "󰤥"
    if sig >= 40: return "󰤢"
    if sig >= 20: return "󰤟"
    return "󰤯"

out = subprocess.check_output(
    ["nmcli", "--terse", "--fields", "IN-USE,SECURITY,SIGNAL,SSID", "device", "wifi", "list"],
    text=True,
    stderr=subprocess.DEVNULL,
)

nets = {}
for line in out.splitlines():
    parts = split_terse(line)
    if len(parts) < 4:
        continue
    in_use, sec, sig_s, ssid = parts[0].strip(), parts[1].strip(), parts[2].strip(), ":".join(parts[3:]).strip()
    if not ssid:
        continue
    try:
        sig = int(sig_s)
    except ValueError:
        sig = 0
    active = (in_use == "*")
    prev = nets.get(ssid)
    if prev is None or (active and not prev[0]) or (active == prev[0] and sig > prev[1]):
        nets[ssid] = (active, sig, sec)

for ssid, (active, sig, sec) in sorted(nets.items(), key=lambda kv: (not kv[1][0], -kv[1][1], kv[0].lower())):
    marker = "●" if active else " "
    lock = "󰌾" if sec and sec != "--" else " "
    label = f"{marker} {sig_icon(sig)} {lock} {ssid} ({sig}%)"
    print(f"{label}\t{ssid}\t{sec}")
PY
}

mapfile -t entries < <(list_networks)

menu="󰤭  Disable Wi-Fi\n󰑐  Rescan networks"
for row in "${entries[@]}"; do
    label="${row%%$'\t'*}"
    menu+="\n${label}"
done

chosen="$(printf "%b\n" "$menu" | "${rofi_cmd[@]}")" || exit 0
[[ -z "$chosen" ]] && exit 0

case "$chosen" in
    *"Disable Wi-Fi")
        nmcli radio wifi off
        notify-send "Wi-Fi" "Wi-Fi disabled"
        exit 0
        ;;
    *"Rescan networks")
        notify-send "Wi-Fi" "Scanning networks..."
        nmcli device wifi rescan >/dev/null 2>&1 || true
        sleep 1
        exec "$0"
        ;;
esac

# Look up exact SSID and security from entries
ssid=""
sec=""
for row in "${entries[@]}"; do
    label="${row%%$'\t'*}"
    if [[ "$label" == "$chosen" ]]; then
        rest="${row#*$'\t'}"
        ssid="${rest%%$'\t'*}"
        sec="${rest#*$'\t'}"
        break
    fi
done

[[ -z "$ssid" ]] && exit 1

# If already a saved connection, connect directly
if nmcli -t -f NAME connection show | grep -Fxq -- "$ssid"; then
    if nmcli connection up id "$ssid" >/dev/null 2>&1; then
        notify-send "Wi-Fi" "Connected to $ssid"
    else
        notify-send -u critical "Wi-Fi" "Failed to connect to $ssid"
    fi
    exit 0
fi

# Otherwise prompt for password if secured
if [[ -n "$sec" && "$sec" != "--" ]]; then
    pass="$(rofi -dmenu -password -p "password" -theme-str 'window { width: 320px; } listview { lines: 0; }' </dev/null)" || exit 0
    [[ -z "$pass" ]] && exit 0
    if nmcli device wifi connect "$ssid" password "$pass" >/dev/null 2>&1; then
        notify-send "Wi-Fi" "Connected to $ssid"
    else
        notify-send -u critical "Wi-Fi" "Failed to connect to $ssid (check password)"
    fi
else
    if nmcli device wifi connect "$ssid" >/dev/null 2>&1; then
        notify-send "Wi-Fi" "Connected to $ssid"
    else
        notify-send -u critical "Wi-Fi" "Failed to connect to $ssid"
    fi
fi
