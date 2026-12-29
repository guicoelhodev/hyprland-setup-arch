#!/usr/bin/env bash
# Etapa 3: Instalação dos pacotes base (pacman e AUR)

ui_step 3 6 "Pacotes Base do Setup"

mapfile -t core_pkgs < <(read_packages_file "$REPO_DIR/packages/core.txt")
ui_info "Instalando ${#core_pkgs[@]} pacotes oficiais via pacman..."
sudo pacman -S --needed "${core_pkgs[@]}"
ui_ok "Pacotes oficiais instalados."

mapfile -t aur_pkgs < <(read_packages_file "$REPO_DIR/packages/aur.txt")
ui_info "Instalando pacotes AUR obrigatórios via ${AUR_HELPER}: ${aur_pkgs[*]}"
"$AUR_HELPER" -S --needed "${aur_pkgs[@]}"
ui_ok "Pacotes AUR obrigatórios instalados."
