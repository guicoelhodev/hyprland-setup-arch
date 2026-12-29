#!/usr/bin/env bash
# Step 4: Preferences and optional modules

ui_step 4 6 "Preferences & Optional Modules"

# 1. Keyboard layout
ui_choose "Which keyboard layout do you want to use in Hyprland?" \
    "us (international — setup default)" \
    "br (ABNT2)"

if [[ "$UI_CHOICE_INDEX" -eq 2 ]]; then
    KB_LAYOUT="br-abnt2"
else
    KB_LAYOUT="us-intl"
fi
export KB_LAYOUT
ui_ok "Selected layout: $KB_LAYOUT"

# 2. System monitor widget (syswidget.py)
printf "\n"
if ui_confirm "Enable the desktop system monitor widget (syswidget.py)?" "Y"; then
    INSTALL_SYSWIDGET="true"
    ui_ok "syswidget.py will remain enabled on autostart."
else
    INSTALL_SYSWIDGET="false"
    ui_info "syswidget.py will be disabled (commented out in hyprland.lua)."
fi
export INSTALL_SYSWIDGET

# 3. Waybar mpris module / Spotifast
printf "\n%s%sAbout Spotifast and the Waybar mpris module:%s\n" "$CYAN" "$BOLD" "$RESET"
printf "  • %sSpotifast%s (https://spotifast.rocks) is a native, lightweight Spotify client\n" "$BOLD" "$RESET"
printf "    available on the AUR — it uses far less memory than the official Electron app.\n"
printf "  • The %smpris%s module on Waybar adds a Spotify icon to the top bar with:\n" "$BOLD" "$RESET"
printf "    - Tooltip showing the current track and artist\n"
printf "    - Left click: opens a GTK4 popover (album art, playback controls & volume)\n"
printf "    - Middle click: play/pause | Right click: next track | Scroll: volume\n\n"

INSTALL_MPRIS="false"
INSTALL_SPOTIFAST="false"
if ui_confirm "Keep the mpris module (Spotifast) on Waybar?" "Y"; then
    INSTALL_MPRIS="true"
    if ui_confirm "Install the 'spotifast' package via ${AUR_HELPER} now?" "Y"; then
        "$AUR_HELPER" -S --needed spotifast
        INSTALL_SPOTIFAST="true"
        ui_ok "Spotifast installed."
    else
        ui_info "mpris module kept on Waybar (you can install 'spotifast' later)."
    fi
else
    ui_info "mpris module will be removed from Waybar."
fi
export INSTALL_MPRIS INSTALL_SPOTIFAST

# 4. Terminal utilities (btop + fastfetch)
printf "\n"
INSTALL_TERM_EXTRAS="false"
if ui_confirm "Install and apply configs for terminal utilities (btop and fastfetch)?" "Y"; then
    mapfile -t term_pkgs < <(read_packages_file "$REPO_DIR/packages/optional-terminal.txt")
    sudo pacman -S --needed "${term_pkgs[@]}"
    INSTALL_TERM_EXTRAS="true"
    ui_ok "btop and fastfetch installed."
else
    ui_info "btop and fastfetch skipped."
fi
export INSTALL_TERM_EXTRAS

# 5. Zsh + Oh My Posh
printf "\n"
INSTALL_SHELL_ZSH="false"
if ui_confirm "Install and apply Zsh + Oh My Posh configs (zsh, fzf, eza, neovim, oh-my-posh-bin)?" "N"; then
    mapfile -t shell_pkgs < <(read_packages_file "$REPO_DIR/packages/optional-shell.txt")
    sudo pacman -S --needed "${shell_pkgs[@]}"
    "$AUR_HELPER" -S --needed oh-my-posh-bin
    INSTALL_SHELL_ZSH="true"
    ui_ok "Shell packages installed."
    if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
        ui_warn "~/.oh-my-zsh not found. Install Oh My Zsh (plus zsh-autosuggestions, zsh-syntax-highlighting, fast-syntax-highlighting) to use all plugins in .zshrc."
    fi
else
    ui_info "Zsh + Oh My Posh setup skipped."
fi
export INSTALL_SHELL_ZSH

# 6. Display Manager
ui_choose "Which Display Manager would you like to configure?" \
    "Keep current / launch from TTY" \
    "GDM (gdm)" \
    "SDDM (sddm)"

case "$UI_CHOICE_INDEX" in
    1) DM_CHOICE="none" ;;
    2)
        DM_CHOICE="gdm"
        sudo pacman -S --needed gdm
        ui_ok "GDM installed."
        ;;
    3)
        DM_CHOICE="sddm"
        sudo pacman -S --needed sddm
        ui_ok "SDDM installed."
        ;;
esac
export DM_CHOICE
