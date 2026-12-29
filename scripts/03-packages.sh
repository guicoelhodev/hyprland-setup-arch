#!/usr/bin/env bash
# Step 3: Core package installation (pacman and AUR)

ui_step 3 6 "Core Setup Packages"

mapfile -t core_pkgs < <(read_packages_file "$REPO_DIR/packages/core.txt")
ui_info "Installing ${#core_pkgs[@]} official packages via pacman..."
sudo pacman -S --needed "${core_pkgs[@]}"
ui_ok "Official packages installed."

mapfile -t aur_pkgs < <(read_packages_file "$REPO_DIR/packages/aur.txt")
ui_info "Installing required AUR packages via ${AUR_HELPER}: ${aur_pkgs[*]}"
"$AUR_HELPER" -S --needed "${aur_pkgs[@]}"
ui_ok "Required AUR packages installed."
