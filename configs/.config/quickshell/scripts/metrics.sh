#!/usr/bin/env bash
set -euo pipefail

EXPANDED="${1:-0}"
STATE_FILE="/tmp/qs-metrics-state"

# Read previous state
prev_total=0 prev_idle=0 prev_rx=0 prev_tx=0 prev_ts=0
if [[ -f "$STATE_FILE" ]]; then
    read -r prev_total prev_idle prev_rx prev_tx prev_ts < "$STATE_FILE" || true
fi

# CPU
read -r _ u n s i io irq sirq st _ _ < /proc/stat
total=$((u + n + s + i + io + irq + sirq + st))
idle=$((i + io))
cpu_pct=0
if (( prev_total > 0 && total > prev_total )); then
    dt=$((total - prev_total))
    di=$((idle - prev_idle))
    cpu_pct=$(( (dt - di) * 100 / dt ))
fi

# Network (aggregate non-loopback)
rx=0 tx=0
while read -r line; do
    [[ "$line" == *:* ]] || continue
    iface="${line%%:*}"
    iface="${iface// /}"
    [[ "$iface" == "lo" ]] && continue
    rest="${line#*:}"
    read -r r _ _ _ _ _ _ _ t _ <<< "$rest"
    rx=$((rx + r))
    tx=$((tx + t))
done < /proc/net/dev

now_ts=$(date +%s%3N)
rx_bps=0 tx_bps=0
if (( prev_ts > 0 && now_ts > prev_ts )); then
    ms=$((now_ts - prev_ts))
    rx_bps=$(( (rx - prev_rx) * 1000 / ms ))
    tx_bps=$(( (tx - prev_tx) * 1000 / ms ))
    (( rx_bps < 0 )) && rx_bps=0
    (( tx_bps < 0 )) && tx_bps=0
fi

printf '%s %s %s %s %s\n' "$total" "$idle" "$rx" "$tx" "$now_ts" > "$STATE_FILE"

# RAM
mem_total=$(awk '/^MemTotal:/ {print $2}' /proc/meminfo)
mem_avail=$(awk '/^MemAvailable:/ {print $2}' /proc/meminfo)
mem_used=$((mem_total - mem_avail))
mem_pct=$((mem_used * 100 / mem_total))
mem_used_gb=$(awk -v u="$mem_used" 'BEGIN {printf "%.1f", u/1048576}')
mem_total_gb=$(awk -v t="$mem_total" 'BEGIN {printf "%.1f", t/1048576}')

# CPU temp
temp_c=0
for tz in /sys/class/thermal/thermal_zone*; do
    [[ -r "$tz/type" && -r "$tz/temp" ]] || continue
    t=$(<"$tz/type")
    if [[ "$t" == "x86_pkg_temp" || "$t" == "TCPU" || "$t" == "acpitz" ]]; then
        raw=$(<"$tz/temp")
        temp_c=$((raw / 1000))
        break
    fi
done
if (( temp_c == 0 )); then
    for hw in /sys/class/hwmon/hwmon*/temp1_input; do
        [[ -r "$hw" ]] || continue
        raw=$(<"$hw")
        if (( raw > 0 )); then
            temp_c=$((raw / 1000))
            break
        fi
    done
fi

# Extra details only when expanded
disk_pct=0 disk_used="" disk_total="" uptime_str="" host="" gpu_name="" gpu_pct="" gpu_temp="" gpu_mem="" fan_rpm=""
if [[ "$EXPANDED" == "1" ]]; then
    read -r _ disk_total disk_used _ disk_pct_s _ < <(df -h / | awk 'NR==2{print $1, $2, $3, $4, $5, $6}')
    disk_pct="${disk_pct_s%%%}"
    uptime_s=$(awk '{print int($1)}' /proc/uptime)
    d=$((uptime_s / 86400))
    h=$(( (uptime_s % 86400) / 3600 ))
    m=$(( (uptime_s % 3600) / 60 ))
    if (( d > 0 )); then uptime_str="${d}d ${h}h ${m}m"
    elif (( h > 0 )); then uptime_str="${h}h ${m}m"
    else uptime_str="${m}m"; fi
    host=$(cat /etc/hostname 2>/dev/null || uname -n)
    [[ -z "$host" ]] && host=$(uname -n)

    for fi_file in /sys/class/hwmon/hwmon*/fan1_input; do
        if [[ -r "$fi_file" ]]; then
            fan_rpm=$(<"$fi_file")
            break
        fi
    done

    if command -v nvidia-smi >/dev/null 2>&1; then
        gpu_line=$(timeout 1 nvidia-smi --query-gpu=name,utilization.gpu,temperature.gpu,memory.used,memory.total --format=csv,noheader,nounits 2>/dev/null | head -n1 || true)
        if [[ -n "$gpu_line" ]]; then
            IFS=',' read -r gn gp gt gmu gmt <<< "$gpu_line"
            gpu_name="$(echo "$gn" | sed 's/^ *//;s/ *$//;s/NVIDIA GeForce //')"
            gpu_pct="$(echo "$gp" | tr -d ' ')"
            gpu_temp="$(echo "$gt" | tr -d ' ')"
            gpu_mem="$(echo "$gmu" | tr -d ' ')/$(echo "$gmt" | tr -d ' ')M"
        fi
    fi
fi

# Minimal JSON output
esc() { printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'; }
printf '{"cpu":%d,"ram":%d,"ramUsed":"%s","ramTotal":"%s","temp":%d,"rx":%d,"tx":%d,"disk":%d,"diskUsed":"%s","diskTotal":"%s","uptime":"%s","host":"%s","fan":"%s","gpuName":"%s","gpuPct":"%s","gpuTemp":"%s","gpuMem":"%s"}\n' \
    "$cpu_pct" "$mem_pct" "$mem_used_gb" "$mem_total_gb" "$temp_c" "$rx_bps" "$tx_bps" \
    "$disk_pct" "$(esc "$disk_used")" "$(esc "$disk_total")" "$(esc "$uptime_str")" "$(esc "$host")" "$(esc "$fan_rpm")" \
    "$(esc "$gpu_name")" "$(esc "$gpu_pct")" "$(esc "$gpu_temp")" "$(esc "$gpu_mem")"
