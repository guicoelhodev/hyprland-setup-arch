#!/usr/bin/env bash
# Step 2: GPU compatibility (AMD / NVIDIA / Hybrid / Intel)

ui_step 2 6 "GPU Configuration"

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

if [[ "$GPU_CHOICE" == "amd" || "$GPU_CHOICE" == "hybrid" ]]; then
    mapfile -t amd_pkgs < <(read_packages_file "$REPO_DIR/packages/gpu-amd.txt")
    ui_info "Installing AMD userspace packages: ${amd_pkgs[*]}"
    sudo pacman -S --needed "${amd_pkgs[@]}"
    ui_ok "AMD packages installed."
fi

if [[ "$GPU_CHOICE" == "nvidia" || "$GPU_CHOICE" == "hybrid" ]]; then
    mapfile -t nvidia_pkgs < <(read_packages_file "$REPO_DIR/packages/gpu-nvidia.txt")
    ui_info "Installing NVIDIA userspace packages: ${nvidia_pkgs[*]}"
    ui_warn "Make sure the appropriate kernel driver (e.g. nvidia-open or nvidia-dkms) is already installed for your kernel."
    sudo pacman -S --needed "${nvidia_pkgs[@]}"
    ui_ok "NVIDIA packages installed."
fi

if [[ "$GPU_CHOICE" == "other" ]]; then
    ui_info "GPU package step skipped. NVIDIA environment variables will be disabled in hyprland.lua."
fi
