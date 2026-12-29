#!/usr/bin/env bash
# Step 3: Unattended batch package installation (pacman + AUR)

ui_step 3 5 "Installing Packages"

# Authenticate sudo once and keep it alive during package installation
if ! sudo -v; then
    ui_error "Failed to acquire sudo credentials."
    exit 1
fi

(
    while true; do
        sleep 60
        sudo -n true 2>/dev/null || exit 0
    done
) &
SUDO_KEEPALIVE_PID=$!
cleanup_sudo_keepalive() {
    if [[ -n "${SUDO_KEEPALIVE_PID:-}" ]]; then
        kill "$SUDO_KEEPALIVE_PID" 2>/dev/null || true
    fi
}
trap cleanup_sudo_keepalive EXIT

# Build official pacman package list
pacman_pkgs=()
mapfile -t core_pkgs < <(read_packages_file "$REPO_DIR/packages/core.txt")
pacman_pkgs+=("${core_pkgs[@]}")

if [[ "$GPU_CHOICE" == "amd" || "$GPU_CHOICE" == "hybrid" ]]; then
    mapfile -t amd_pkgs < <(read_packages_file "$REPO_DIR/packages/gpu-amd.txt")
    pacman_pkgs+=("${amd_pkgs[@]}")
fi

if [[ "$GPU_CHOICE" == "nvidia" || "$GPU_CHOICE" == "hybrid" ]]; then
    mapfile -t nvidia_pkgs < <(read_packages_file "$REPO_DIR/packages/gpu-nvidia.txt")
    pacman_pkgs+=("${nvidia_pkgs[@]}")
    ui_warn "NVIDIA selected: make sure the matching kernel driver (e.g. nvidia-open or nvidia-dkms) is installed for your kernel."
fi

if [[ "$INSTALL_TERM_EXTRAS" == "true" ]]; then
    mapfile -t term_pkgs < <(read_packages_file "$REPO_DIR/packages/optional-terminal.txt")
    pacman_pkgs+=("${term_pkgs[@]}")
fi

if [[ "$INSTALL_SHELL_ZSH" == "true" ]]; then
    mapfile -t shell_pkgs < <(read_packages_file "$REPO_DIR/packages/optional-shell.txt")
    pacman_pkgs+=("${shell_pkgs[@]}")
fi

if [[ "$DM_CHOICE" == "gdm" || "$DM_CHOICE" == "sddm" ]]; then
    pacman_pkgs+=("$DM_CHOICE")
fi

# Build AUR package list
aur_pkgs=()
mapfile -t base_aur_pkgs < <(read_packages_file "$REPO_DIR/packages/aur.txt")
aur_pkgs+=("${base_aur_pkgs[@]}")

if [[ "$INSTALL_SPOTIFAST" == "true" ]]; then
    aur_pkgs+=("spotifast")
fi

if [[ "$INSTALL_SHELL_ZSH" == "true" ]]; then
    aur_pkgs+=("oh-my-posh-bin")
fi

ui_info "Installing ${#pacman_pkgs[@]} official packages via pacman (--noconfirm)..."
sudo pacman -S --needed --noconfirm "${pacman_pkgs[@]}"
ui_ok "Official packages installed."

ui_info "Installing ${#aur_pkgs[@]} AUR packages via ${AUR_HELPER} (--noconfirm): ${aur_pkgs[*]}"
"$AUR_HELPER" -S --needed --noconfirm "${aur_pkgs[@]}"
ui_ok "AUR packages installed."

if [[ "$INSTALL_SHELL_ZSH" == "true" && ! -d "$HOME/.oh-my-zsh" ]]; then
    ui_warn "~/.oh-my-zsh not found. Install Oh My Zsh (plus zsh-autosuggestions, zsh-syntax-highlighting, fast-syntax-highlighting) to use all plugins in .zshrc."
fi
