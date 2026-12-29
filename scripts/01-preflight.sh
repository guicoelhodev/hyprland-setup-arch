#!/usr/bin/env bash
# Step 1: Preflight checks and required AUR helper selection

ui_step 1 5 "Prerequisites & AUR Helper"

if [[ "$EUID" -eq 0 ]]; then
    ui_error "Do not run this installer as root. Run it as your regular user."
    exit 1
fi

if ! command -v pacman >/dev/null 2>&1; then
    ui_error "pacman not found. This setup targets Arch Linux (and derivatives)."
    exit 1
fi

if [[ ! -f /etc/arch-release ]]; then
    ui_warn "/etc/arch-release not found. Continuing because pacman is available."
fi

ui_choose "Which AUR helper do you use on this system?" "paru" "yay"
AUR_HELPER="$UI_CHOICE"
export AUR_HELPER

if ! command -v "$AUR_HELPER" >/dev/null 2>&1; then
    printf "\n"
    ui_error "AUR helper '${AUR_HELPER}' is not installed."
    ui_error "Required prerequisite: please install 'paru' or 'yay' before running this script."
    ui_info "This installer does not install AUR helpers automatically."
    exit 1
fi

ui_ok "AUR helper detected: $AUR_HELPER ($(command -v "$AUR_HELPER"))"
