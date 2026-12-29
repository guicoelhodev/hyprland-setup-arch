#!/usr/bin/env bash
# Etapa 2: Compatibilidade de GPU (AMD / NVIDIA / Híbrida / Intel)

ui_step 2 6 "Configuração de GPU"

ui_choose "Qual GPU este sistema utiliza?" \
    "AMD" \
    "NVIDIA" \
    "Híbrida (AMD + NVIDIA)" \
    "Intel / Pular etapa de GPU"

case "$UI_CHOICE_INDEX" in
    1) GPU_CHOICE="amd" ;;
    2) GPU_CHOICE="nvidia" ;;
    3) GPU_CHOICE="hybrid" ;;
    4) GPU_CHOICE="other" ;;
esac
export GPU_CHOICE

if [[ "$GPU_CHOICE" == "amd" || "$GPU_CHOICE" == "hybrid" ]]; then
    mapfile -t amd_pkgs < <(read_packages_file "$REPO_DIR/packages/gpu-amd.txt")
    ui_info "Instalando pacotes userspace AMD: ${amd_pkgs[*]}"
    sudo pacman -S --needed "${amd_pkgs[@]}"
    ui_ok "Pacotes AMD instalados."
fi

if [[ "$GPU_CHOICE" == "nvidia" || "$GPU_CHOICE" == "hybrid" ]]; then
    mapfile -t nvidia_pkgs < <(read_packages_file "$REPO_DIR/packages/gpu-nvidia.txt")
    ui_info "Instalando pacotes userspace NVIDIA: ${nvidia_pkgs[*]}"
    ui_warn "Certifique-se de que o driver de kernel adequado (ex.: nvidia-open ou nvidia-dkms) já está instalado para o seu kernel."
    sudo pacman -S --needed "${nvidia_pkgs[@]}"
    ui_ok "Pacotes NVIDIA instalados."
fi

if [[ "$GPU_CHOICE" == "other" ]]; then
    ui_info "Etapa de pacotes de GPU ignorada. As variáveis NVIDIA serão desativadas no hyprland.lua."
fi
