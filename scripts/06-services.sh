#!/usr/bin/env bash
# Etapa 6: Serviços systemd e resumo final

ui_step 6 6 "Serviços e Finalização"

enable_service_if_exists() {
    local svc="$1"
    local start_now="${2:-true}"

    if systemctl list-unit-files "${svc}.service" >/dev/null 2>&1 && \
       systemctl list-unit-files "${svc}.service" | grep -q "^${svc}\.service"; then
        if [[ "$start_now" == "true" ]]; then
            sudo systemctl enable --now "$svc"
        else
            sudo systemctl enable "$svc"
        fi
        ui_ok "Serviço habilitado: $svc"
    else
        ui_warn "Serviço não encontrado (pulado): $svc"
    fi
}

enable_service_if_exists "NetworkManager" "true"
enable_service_if_exists "bluetooth" "true"

if [[ "${DM_CHOICE:-none}" == "gdm" || "${DM_CHOICE:-none}" == "sddm" ]]; then
    enable_service_if_exists "$DM_CHOICE" "false"
fi

printf "\n%s%s==================================================%s\n" "$GREEN" "$BOLD" "$RESET"
printf "%s%s  Instalação concluída!%s\n" "$GREEN" "$BOLD" "$RESET"
printf "%s%s==================================================%s\n\n" "$GREEN" "$BOLD" "$RESET"

ui_info "Resumo:"
printf "  • AUR Helper: %s\n" "${AUR_HELPER:-N/A}"
printf "  • GPU:        %s\n" "${GPU_CHOICE:-N/A}"
printf "  • Teclado:    %s\n" "${KB_LAYOUT:-us-intl}"
printf "  • syswidget:  %s\n" "${INSTALL_SYSWIDGET:-true}"
printf "  • mpris:      %s\n" "${INSTALL_MPRIS:-true}"
printf "  • DM:         %s\n" "${DM_CHOICE:-none}"

if (( BACKUPS_CREATED > 0 )); then
    printf "\n"
    ui_warn "Foram criados ${BACKUPS_CREATED} backup(s) com sufixo '.bak.${BACKUP_TIMESTAMP}'."
fi

printf "\n%sPróximos passos:%s\n" "$BOLD" "$RESET"
printf "  1. Os wallpapers padrão (%sLady.png%s e %sAnime-Purple-Eyes.png%s) já foram copiados para %s~/wallpapers/%s — use %sSuper + W%s para alternar.\n" "$CYAN" "$RESET" "$CYAN" "$RESET" "$CYAN" "$RESET" "$CYAN" "$RESET"
printf "  2. Reinicie a sessão (ou o sistema) e selecione %sHyprland%s.\n" "$CYAN" "$RESET"
printf "  3. Consulte %sdocs/keybindings.md%s para ver todos os atalhos.\n\n" "$CYAN" "$RESET"
