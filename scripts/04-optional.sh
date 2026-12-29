#!/usr/bin/env bash
# Etapa 4: Preferências e módulos opcionais

ui_step 4 6 "Preferências e Módulos Opcionais"

# 1. Layout de teclado
ui_choose "Qual layout de teclado deseja usar no Hyprland?" \
    "us (internacional — padrão do setup)" \
    "br (ABNT2)"

if [[ "$UI_CHOICE_INDEX" -eq 2 ]]; then
    KB_LAYOUT="br-abnt2"
else
    KB_LAYOUT="us-intl"
fi
export KB_LAYOUT
ui_ok "Layout selecionado: $KB_LAYOUT"

# 2. Widget de monitoramento (syswidget.py)
printf "\n"
if ui_confirm "Ativar o widget de monitoramento na área de trabalho (syswidget.py)?" "S"; then
    INSTALL_SYSWIDGET="true"
    ui_ok "syswidget.py será mantido ativo no autostart."
else
    INSTALL_SYSWIDGET="false"
    ui_info "syswidget.py será desativado (comentado no hyprland.lua)."
fi
export INSTALL_SYSWIDGET

# 3. Módulo mpris / Spotifast na Waybar
printf "\n%s%sSobre o Spotifast e o módulo mpris da Waybar:%s\n" "$CYAN" "$BOLD" "$RESET"
printf "  • O %sSpotifast%s (https://spotifast.rocks) é um cliente nativo e leve para Spotify\n" "$BOLD" "$RESET"
printf "    disponível no AUR — consome bem menos memória que o app oficial em Electron.\n"
printf "  • O módulo %smpris%s na Waybar adiciona um ícone na barra superior com:\n" "$BOLD" "$RESET"
printf "    - Tooltip mostrando a música e o artista atuais\n"
printf "    - Clique esquerdo: abre o popover GTK4 (capa do álbum, controles e volume)\n"
printf "    - Clique do meio: play/pause | Clique direito: próxima faixa | Scroll: volume\n\n"

INSTALL_MPRIS="false"
INSTALL_SPOTIFAST="false"
if ui_confirm "Manter o módulo mpris (Spotifast) na Waybar?" "S"; then
    INSTALL_MPRIS="true"
    if ui_confirm "Deseja instalar o pacote 'spotifast' via ${AUR_HELPER} agora?" "S"; then
        "$AUR_HELPER" -S --needed spotifast
        INSTALL_SPOTIFAST="true"
        ui_ok "Spotifast instalado."
    else
        ui_info "Módulo mpris mantido na Waybar (você pode instalar 'spotifast' depois)."
    fi
else
    ui_info "Módulo mpris será removido da Waybar."
fi
export INSTALL_MPRIS INSTALL_SPOTIFAST

# 4. Utilitários de terminal (btop + fastfetch)
printf "\n"
INSTALL_TERM_EXTRAS="false"
if ui_confirm "Instalar e aplicar configs de utilitários de terminal (btop e fastfetch)?" "S"; then
    mapfile -t term_pkgs < <(read_packages_file "$REPO_DIR/packages/optional-terminal.txt")
    sudo pacman -S --needed "${term_pkgs[@]}"
    INSTALL_TERM_EXTRAS="true"
    ui_ok "btop e fastfetch instalados."
else
    ui_info "btop e fastfetch ignorados."
fi
export INSTALL_TERM_EXTRAS

# 5. Shell Zsh + Oh My Posh
printf "\n"
INSTALL_SHELL_ZSH="false"
if ui_confirm "Instalar e aplicar configs do Zsh + Oh My Posh (zsh, fzf, eza, neovim, oh-my-posh-bin)?" "N"; then
    mapfile -t shell_pkgs < <(read_packages_file "$REPO_DIR/packages/optional-shell.txt")
    sudo pacman -S --needed "${shell_pkgs[@]}"
    "$AUR_HELPER" -S --needed oh-my-posh-bin
    INSTALL_SHELL_ZSH="true"
    ui_ok "Pacotes de shell instalados."
    if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
        ui_warn "~/.oh-my-zsh não foi encontrado. Instale o Oh My Zsh (e plugins zsh-autosuggestions, zsh-syntax-highlighting, fast-syntax-highlighting) para usar toda a config do .zshrc."
    fi
else
    ui_info "Configuração de Zsh + Oh My Posh ignorada."
fi
export INSTALL_SHELL_ZSH

# 6. Display Manager
ui_choose "Qual Display Manager deseja configurar?" \
    "Manter atual / iniciar pelo TTY" \
    "GDM (gdm)" \
    "SDDM (sddm)"

case "$UI_CHOICE_INDEX" in
    1) DM_CHOICE="none" ;;
    2)
        DM_CHOICE="gdm"
        sudo pacman -S --needed gdm
        ui_ok "GDM instalado."
        ;;
    3)
        DM_CHOICE="sddm"
        sudo pacman -S --needed sddm
        ui_ok "SDDM instalado."
        ;;
esac
export DM_CHOICE
