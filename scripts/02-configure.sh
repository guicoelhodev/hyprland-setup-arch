#!/usr/bin/env bash
# Step 2: Interactive configuration wizard (all questions upfront, single confirmation)

ui_step 2 5 "Interactive Configuration"
printf "Answer the questions below. Nothing will be installed until you confirm at the end.\n"

# 1. GPU
ui_choose "Which GPU does this system use?" \
    "AMD" \
    "NVIDIA" \
    "Hybrid (AMD + NVIDIA)" \
    "Intel / Skip GPU step"

case "$UI_CHOICE_INDEX" in
    1) GPU_CHOICE="amd" ;;
    2) GPU_CHOICE="nvidia" ;;
    3) GPU_CHOICE="hybrid" ;;
    4) GPU_CHOICE="other" ;;
esac
export GPU_CHOICE

# 2. Keyboard layout
ui_choose "Which keyboard layout do you want to use in Hyprland?" \
    "us (international — setup default)" \
    "br (ABNT2)"

if [[ "$UI_CHOICE_INDEX" -eq 2 ]]; then
    KB_LAYOUT="br-abnt2"
else
    KB_LAYOUT="us-intl"
fi
export KB_LAYOUT

# 3. System monitor widget (syswidget.py)
printf "\n"
if ui_confirm "Enable the desktop system monitor widget (syswidget.py)?" "Y"; then
    INSTALL_SYSWIDGET="true"
else
    INSTALL_SYSWIDGET="false"
fi
export INSTALL_SYSWIDGET

# 4. Waybar mpris module / Spotifast (config only — package is installed separately)
printf "\n%s%sAbout Spotifast and the Waybar mpris module:%s\n" "$CYAN" "$BOLD" "$RESET"
printf "  • %sSpotifast%s (https://spotifast.rocks) is a native, lightweight Spotify client\n" "$BOLD" "$RESET"
printf "    available on the AUR — it uses far less memory than the official Electron app.\n"
printf "  • The %smpris%s module on Waybar adds a Spotify icon to the top bar with:\n" "$BOLD" "$RESET"
printf "    - Tooltip showing the current track and artist\n"
printf "    - Left click: opens a GTK4 popover (album art, playback controls & volume)\n"
printf "    - Middle click: play/pause | Right click: next track | Scroll: volume\n"
printf "  • Note: this installer only keeps or removes the Waybar config — it does %snot%s install\n" "$BOLD" "$RESET"
printf "    Spotifast itself (you can install it separately via '%s -S spotifast-bin' or 'spotifast').\n\n" "$AUR_HELPER"

if ui_confirm "Keep the mpris module (Spotifast config) on Waybar?" "Y"; then
    INSTALL_MPRIS="true"
else
    INSTALL_MPRIS="false"
fi
export INSTALL_MPRIS

# 5. Terminal utilities (btop + fastfetch)
printf "\n"
if ui_confirm "Install and apply configs for terminal utilities (btop and fastfetch)?" "Y"; then
    INSTALL_TERM_EXTRAS="true"
else
    INSTALL_TERM_EXTRAS="false"
fi
export INSTALL_TERM_EXTRAS

# 6. Zsh + Oh My Posh
printf "\n"
if ui_confirm "Install and apply Zsh + Oh My Posh configs (zsh, fzf, eza, neovim, oh-my-posh-bin)?" "N"; then
    INSTALL_SHELL_ZSH="true"
else
    INSTALL_SHELL_ZSH="false"
fi
export INSTALL_SHELL_ZSH

# 7. Display Manager
ui_choose "Which Display Manager would you like to configure?" \
    "Keep current / launch from TTY (do not touch existing login manager)" \
    "SDDM (graphical, custom dark theme with Lady.png)" \
    "greetd + tuigreet (ultra-light TUI)"

case "$UI_CHOICE_INDEX" in
    1) DM_CHOICE="none" ;;
    2) DM_CHOICE="sddm" ;;
    3) DM_CHOICE="greetd" ;;
esac
export DM_CHOICE

# ------------------------------------------------------------------
# Review Summary & Single Confirmation
# ------------------------------------------------------------------
printf "\n%s%s==================================================%s\n" "$CYAN" "$BOLD" "$RESET"
printf "%s%s  Configuration Summary%s\n" "$CYAN" "$BOLD" "$RESET"
printf "%s%s==================================================%s\n\n" "$CYAN" "$BOLD" "$RESET"

printf "  • AUR Helper:        %s\n" "$AUR_HELPER"
printf "  • GPU:               %s\n" "$GPU_CHOICE"
printf "  • Keyboard layout:   %s\n" "$KB_LAYOUT"
printf "  • syswidget.py:      %s\n" "$INSTALL_SYSWIDGET"
printf "  • Waybar mpris:      %s\n" "$INSTALL_MPRIS"
printf "  • Terminal extras:   %s (btop, fastfetch)\n" "$INSTALL_TERM_EXTRAS"
printf "  • Zsh + Oh My Posh:  %s\n" "$INSTALL_SHELL_ZSH"
printf "  • Display Manager:   %s\n\n" "$DM_CHOICE"

if ! ui_confirm "Proceed with installation?" "Y"; then
    ui_info "Installation cancelled. No changes were made."
    exit 0
fi
