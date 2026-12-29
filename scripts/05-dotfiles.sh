#!/usr/bin/env bash
# Etapa 5: Aplicação dos dotfiles (cópia com backup automático) e personalização

ui_step 5 6 "Aplicação dos Dotfiles"

mkdir -p "$HOME/wallpapers"
ui_ok "Pasta garantida: $HOME/wallpapers"

for wall in "$REPO_DIR/configs/wallpapers/"*; do
    if [[ -f "$wall" ]]; then
        cp -a "$wall" "$HOME/wallpapers/"
        ui_ok "Wallpaper copiado: $HOME/wallpapers/$(basename "$wall")"
    fi
done

# Módulos obrigatórios
required_dirs=(
    "hypr"
    "rofi"
    "waybar"
    "swaync"
    "kitty"
    "gtk-3.0"
    "gtk-4.0"
)

for dir in "${required_dirs[@]}"; do
    copy_with_backup "$REPO_DIR/configs/.config/$dir" "$HOME/.config/$dir"
done

# Garantir permissão de execução nos scripts do Hyprland
chmod +x "$HOME/.config/hypr/scripts/"*.sh "$HOME/.config/hypr/scripts/"*.py

# Módulos opcionais: btop e fastfetch
if [[ "${INSTALL_TERM_EXTRAS:-false}" == "true" ]]; then
    copy_with_backup "$REPO_DIR/configs/.config/btop" "$HOME/.config/btop"
    copy_with_backup "$REPO_DIR/configs/.config/fastfetch" "$HOME/.config/fastfetch"
fi

# Módulos opcionais: Zsh + Oh My Posh
if [[ "${INSTALL_SHELL_ZSH:-false}" == "true" ]]; then
    copy_with_backup "$REPO_DIR/configs/.config/ohmyposh" "$HOME/.config/ohmyposh"
    copy_with_backup "$REPO_DIR/configs/.config/zshrc" "$HOME/.config/zshrc"
    copy_with_backup "$REPO_DIR/configs/.zshrc" "$HOME/.zshrc"
fi

# ------------------------------------------------------------------
# Personalizações aplicadas SOMENTE nas cópias em $HOME
# ------------------------------------------------------------------
HYPR_LUA="$HOME/.config/hypr/hyprland.lua"
WAYBAR_CFG="$HOME/.config/waybar/config.jsonc"

# 1. GPU não-NVIDIA: comentar variáveis NVIDIA
if [[ "${GPU_CHOICE:-other}" == "amd" || "${GPU_CHOICE:-other}" == "other" ]]; then
    sed -i -E 's|^(hl\.env\("LIBVA_DRIVER_NAME", "nvidia"\))|-- \1|' "$HYPR_LUA"
    sed -i -E 's|^(hl\.env\("__GLX_VENDOR_LIBRARY_NAME", "nvidia"\))|-- \1|' "$HYPR_LUA"
    ui_ok "Variáveis de ambiente NVIDIA desativadas em $HYPR_LUA (compatível com ${GPU_CHOICE})."
fi

# 2. Teclado ABNT2
if [[ "${KB_LAYOUT:-us-intl}" == "br-abnt2" ]]; then
    sed -i 's/kb_layout = "us"/kb_layout = "br"/' "$HYPR_LUA"
    sed -i 's/kb_variant = "intl"/kb_variant = "abnt2"/' "$HYPR_LUA"
    ui_ok "Layout de teclado ajustado para br (ABNT2) em $HYPR_LUA."
fi

# 3. Widget de monitoramento (syswidget.py)
if [[ "${INSTALL_SYSWIDGET:-true}" == "false" ]]; then
    sed -i -E 's|^([[:space:]]*)(hl\.exec_cmd\("~/\.config/hypr/scripts/syswidget\.py"\))|\1-- \2|' "$HYPR_LUA"
    ui_ok "Autostart do syswidget.py comentado em $HYPR_LUA."
fi

# 4. Módulo mpris da Waybar
if [[ "${INSTALL_MPRIS:-true}" == "false" ]]; then
    sed -i 's/"mpris", //' "$WAYBAR_CFG"
    ui_ok "Módulo mpris removido de $WAYBAR_CFG."
fi
