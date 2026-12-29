#!/usr/bin/env bash
# Shared pure-Bash UI helpers (ANSI colors + interactive prompts)

if [[ -t 1 ]]; then
    RED=$'\033[0;31m'
    GREEN=$'\033[0;32m'
    YELLOW=$'\033[1;33m'
    BLUE=$'\033[0;34m'
    CYAN=$'\033[0;36m'
    BOLD=$'\033[1m'
    DIM=$'\033[2m'
    RESET=$'\033[0m'
else
    RED="" GREEN="" YELLOW="" BLUE="" CYAN="" BOLD="" DIM="" RESET=""
fi

ui_banner() {
    printf "\n%s%s==================================================%s\n" "$CYAN" "$BOLD" "$RESET"
    printf "%s%s  HYPRLAND SETUP — ARCH LINUX%s\n" "$CYAN" "$BOLD" "$RESET"
    printf "%s%s==================================================%s\n\n" "$CYAN" "$BOLD" "$RESET"
}

ui_step() {
    local num="$1"
    local total="$2"
    local title="$3"
    printf "\n%s%s[Step %s/%s] %s%s\n" "$BLUE" "$BOLD" "$num" "$total" "$title" "$RESET"
    printf "%s--------------------------------------------------%s\n" "$DIM" "$RESET"
}

ui_info()  { printf "%s==>%s %s\n" "$CYAN" "$RESET" "$*"; }
ui_ok()    { printf "%s[OK]%s %s\n" "$GREEN" "$RESET" "$*"; }
ui_warn()  { printf "%s[WARN]%s %s\n" "$YELLOW" "$RESET" "$*"; }
ui_error() { printf "%s[ERROR]%s %s\n" "$RED" "$RESET" "$*" >&2; }

# Usage: ui_confirm "Question?" "Y" (or "N")
# Returns 0 for Yes, 1 for No
ui_confirm() {
    local prompt="$1"
    local default="${2:-Y}"
    local hint answer

    if [[ "${default^^}" == "Y" ]]; then
        hint="[Y/n]"
    else
        hint="[y/N]"
    fi

    while true; do
        printf "%s%s%s %s: " "$BOLD" "$prompt" "$RESET" "$hint"
        read -r answer || answer=""
        answer="${answer:-$default}"
        case "${answer,,}" in
            y|yes) return 0 ;;
            n|no) return 1 ;;
            *) ui_warn "Invalid response. Please enter 'y' or 'n'." ;;
        esac
    done
}

# Usage: ui_choose "Question?" "Option 1" "Option 2" ...
# Sets UI_CHOICE (selected text) and UI_CHOICE_INDEX (1..N)
ui_choose() {
    local prompt="$1"
    shift
    local options=("$@")
    local count="${#options[@]}"
    local i choice

    printf "\n%s%s%s\n" "$BOLD" "$prompt" "$RESET"
    for i in "${!options[@]}"; do
        printf "  %s%d)%s %s\n" "$CYAN" "$((i + 1))" "$RESET" "${options[$i]}"
    done

    while true; do
        printf "\nEnter your choice [1-%d]: " "$count"
        read -r choice || choice=""
        if [[ "$choice" =~ ^[0-9]+$ ]] && (( choice >= 1 && choice <= count )); then
            UI_CHOICE_INDEX="$choice"
            UI_CHOICE="${options[$((choice - 1))]}"
            return 0
        fi
        ui_warn "Invalid option. Choose a number between 1 and $count."
    done
}

# Read package names from a file, skipping empty lines and comments (#)
read_packages_file() {
    local file="$1"
    [[ -f "$file" ]] || return 1
    grep -Ev '^[[:space:]]*(#|$)' "$file" | sed -E 's/[[:space:]]+#.*$//' | awk '{print $1}'
}
