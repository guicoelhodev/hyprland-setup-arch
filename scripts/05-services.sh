#!/usr/bin/env bash
# Step 5: systemd services and final summary

ui_step 5 5 "Services & Summary"

enable_service_if_exists() {
    local svc="$1"
    local start_now="${2:-true}"
    local force_enable="${3:-false}"
    local enable_args=()

    [[ "$force_enable" == "true" ]] && enable_args+=("--force")

    if systemctl list-unit-files "${svc}.service" >/dev/null 2>&1 && \
       systemctl list-unit-files "${svc}.service" | grep -q "^${svc}\.service"; then
        if [[ "$start_now" == "true" ]]; then
            sudo systemctl enable "${enable_args[@]}" --now "$svc"
        else
            sudo systemctl enable "${enable_args[@]}" "$svc"
        fi
        ui_ok "Service enabled: $svc"
    else
        ui_warn "Service not found (skipped): $svc"
    fi
}

enable_service_if_exists "NetworkManager" "true"
enable_service_if_exists "bluetooth" "true"

if [[ "${DM_CHOICE:-none}" == "sddm" ]]; then
    ui_info "Installing custom SDDM theme (minimal-dark)..."
    sudo mkdir -p /usr/share/sddm/themes/minimal-dark /etc/sddm.conf.d
    sudo cp -a "$REPO_DIR/configs/sddm/minimal-dark/." /usr/share/sddm/themes/minimal-dark/
    sudo cp -a "$REPO_DIR/configs/wallpapers/Lady.png" /usr/share/sddm/themes/minimal-dark/background.png
    printf "[Theme]\nCurrent=minimal-dark\nCursorTheme=Bibata-Modern-Ice\n" | sudo tee /etc/sddm.conf.d/theme.conf >/dev/null
    ui_ok "SDDM theme installed: /usr/share/sddm/themes/minimal-dark"
    enable_service_if_exists "sddm" "false" "true"
elif [[ "${DM_CHOICE:-none}" == "greetd" ]]; then
    if [[ -f /etc/greetd/config.toml ]]; then
        sudo cp -a /etc/greetd/config.toml "/etc/greetd/config.toml.bak.${BACKUP_TIMESTAMP}"
        ui_warn "Backup created: /etc/greetd/config.toml.bak.${BACKUP_TIMESTAMP}"
    fi
    sudo mkdir -p /etc/greetd
    sudo cp -a "$REPO_DIR/configs/greetd/config.toml" /etc/greetd/config.toml
    ui_ok "greetd + tuigreet configured: /etc/greetd/config.toml"
    enable_service_if_exists "greetd" "false" "true"
else
    ui_info "Display Manager left untouched (keep current / TTY)."
fi

printf "\n%s%s==================================================%s\n" "$GREEN" "$BOLD" "$RESET"
printf "%s%s  Installation complete!%s\n" "$GREEN" "$BOLD" "$RESET"
printf "%s%s==================================================%s\n\n" "$GREEN" "$BOLD" "$RESET"

ui_info "Summary:"
printf "  • AUR Helper: %s\n" "${AUR_HELPER:-N/A}"
printf "  • GPU:        %s\n" "${GPU_CHOICE:-N/A}"
printf "  • Keyboard:   %s\n" "${KB_LAYOUT:-us-intl}"
printf "  • SysWidget:  %s\n" "${INSTALL_SYSWIDGET:-true}"
printf "  • MPRIS:      %s\n" "${INSTALL_MPRIS:-true}"
printf "  • DM:         %s\n" "${DM_CHOICE:-none}"

if (( BACKUPS_CREATED > 0 )); then
    printf "\n"
    ui_warn "Created ${BACKUPS_CREATED} backup(s) with suffix '.bak.${BACKUP_TIMESTAMP}'."
fi

printf "\n%sNext steps:%s\n" "$BOLD" "$RESET"
printf "  1. Default wallpapers (%sLady.png%s and %sAnime-Purple-Eyes.png%s) were copied to %s~/wallpapers/%s — press %sSuper + W%s to switch.\n" "$CYAN" "$RESET" "$CYAN" "$RESET" "$CYAN" "$RESET" "$CYAN" "$RESET"
printf "  2. Log out (or reboot) and select %sHyprland%s.\n" "$CYAN" "$RESET"
printf "  3. See %sdocs/keybindings.md%s (or click the dot next to the clock on the top bar) for shortcuts.\n\n" "$CYAN" "$RESET"
