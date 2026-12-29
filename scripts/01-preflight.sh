#!/usr/bin/env bash
# Etapa 1: Verificações iniciais e seleção obrigatória do AUR helper

ui_step 1 6 "Pré-requisitos e AUR Helper"

if [[ "$EUID" -eq 0 ]]; then
    ui_error "Não execute este instalador como root. Execute com seu usuário normal."
    exit 1
fi

if ! command -v pacman >/dev/null 2>&1; then
    ui_error "pacman não encontrado. Este setup foi feito para Arch Linux (e derivados)."
    exit 1
fi

if [[ ! -f /etc/arch-release ]]; then
    ui_warn "Arquivo /etc/arch-release não detectado. Prosseguindo porque pacman está disponível."
fi

ui_choose "Qual AUR helper você utiliza neste sistema?" "paru" "yay"
AUR_HELPER="$UI_CHOICE"
export AUR_HELPER

if ! command -v "$AUR_HELPER" >/dev/null 2>&1; then
    printf "\n"
    ui_error "O AUR helper '${AUR_HELPER}' não está instalado."
    ui_error "Pré-requisito obrigatório: instale 'paru' ou 'yay' antes de executar este script."
    ui_info "Este instalador não se responsabiliza por instalar AUR helpers automaticamente."
    exit 1
fi

ui_ok "AUR helper detectado: $AUR_HELPER ($(command -v "$AUR_HELPER"))"
