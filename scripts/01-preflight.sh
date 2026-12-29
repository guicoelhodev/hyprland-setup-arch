#!/usr/bin/env bash
# Step 1: Preflight checks and automatic AUR helper detection / optional install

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

has_paru=false
has_yay=false
command -v paru >/dev/null 2>&1 && has_paru=true
command -v yay >/dev/null 2>&1 && has_yay=true

if [[ "$has_paru" == "true" && "$has_yay" == "true" ]]; then
    ui_choose "Both paru and yay are installed. Which one would you like to use?" "paru" "yay"
    AUR_HELPER="$UI_CHOICE"
elif [[ "$has_paru" == "true" ]]; then
    AUR_HELPER="paru"
    ui_ok "AUR helper detected: paru"
elif [[ "$has_yay" == "true" ]]; then
    AUR_HELPER="yay"
    ui_ok "AUR helper detected: yay"
else
    printf "\n"
    ui_warn "No AUR helper (paru or yay) was found on this system."
    ui_info "An AUR helper is required to install packages like grimblast-git and bibata-cursor-theme-bin."
    printf "\n"

    if ! ui_confirm "Would you like to install an AUR helper now to continue?" "Y"; then
        ui_error "Cannot continue without an AUR helper (paru or yay)."
        exit 1
    fi

    ui_choose "Which AUR helper would you like to install?" "paru (paru-bin)" "yay (yay-bin)"
    if [[ "$UI_CHOICE_INDEX" -eq 1 ]]; then
        AUR_HELPER="paru"
    else
        AUR_HELPER="yay"
    fi

    ui_info "Installing prerequisites (git, base-devel)..."
    sudo pacman -Sy --needed --noconfirm git base-devel

    tmp_aur_dir="$(mktemp -d)"
    ui_info "Cloning and installing ${AUR_HELPER}-bin..."
    git clone "https://aur.archlinux.org/${AUR_HELPER}-bin.git" "$tmp_aur_dir"
    (cd "$tmp_aur_dir" && makepkg -si --noconfirm)
    rm -rf "$tmp_aur_dir"

    if ! command -v "$AUR_HELPER" >/dev/null 2>&1; then
        ui_error "Failed to install '${AUR_HELPER}'."
        exit 1
    fi
    ui_ok "AUR helper installed: $AUR_HELPER"
fi

export AUR_HELPER
