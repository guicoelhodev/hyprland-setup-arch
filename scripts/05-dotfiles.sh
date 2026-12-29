#!/usr/bin/env bash
# Step 5: Deploy dotfiles (copy with automatic backups) and apply customizations

ui_step 5 6 "Deploying Dotfiles"

mkdir -p "$HOME/wallpapers"
ui_ok "Directory ready: $HOME/wallpapers"

for wall in "$REPO_DIR/configs/wallpapers/"*; do
    if [[ -f "$wall" ]]; then
        cp -a "$wall" "$HOME/wallpapers/"
        ui_ok "Wallpaper copied: $HOME/wallpapers/$(basename "$wall")"
    fi
done

# Required modules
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

# Ensure Hyprland helper scripts are executable
chmod +x "$HOME/.config/hypr/scripts/"*.sh "$HOME/.config/hypr/scripts/"*.py

# Optional modules: btop and fastfetch
if [[ "${INSTALL_TERM_EXTRAS:-false}" == "true" ]]; then
    copy_with_backup "$REPO_DIR/configs/.config/btop" "$HOME/.config/btop"
    copy_with_backup "$REPO_DIR/configs/.config/fastfetch" "$HOME/.config/fastfetch"
fi

# Optional modules: Zsh + Oh My Posh
if [[ "${INSTALL_SHELL_ZSH:-false}" == "true" ]]; then
    copy_with_backup "$REPO_DIR/configs/.config/ohmyposh" "$HOME/.config/ohmyposh"
    copy_with_backup "$REPO_DIR/configs/.config/zshrc" "$HOME/.config/zshrc"
    copy_with_backup "$REPO_DIR/configs/.zshrc" "$HOME/.zshrc"
fi

# ------------------------------------------------------------------
# Customizations applied ONLY to the copies inside $HOME
# ------------------------------------------------------------------
HYPR_LUA="$HOME/.config/hypr/hyprland.lua"
WAYBAR_CFG="$HOME/.config/waybar/config.jsonc"

# 1. Non-NVIDIA GPU: comment out NVIDIA env vars
if [[ "${GPU_CHOICE:-other}" == "amd" || "${GPU_CHOICE:-other}" == "other" ]]; then
    sed -i -E 's|^(hl\.env\("LIBVA_DRIVER_NAME", "nvidia"\))|-- \1|' "$HYPR_LUA"
    sed -i -E 's|^(hl\.env\("__GLX_VENDOR_LIBRARY_NAME", "nvidia"\))|-- \1|' "$HYPR_LUA"
    ui_ok "NVIDIA environment variables disabled in $HYPR_LUA (compatible with ${GPU_CHOICE})."
fi

# 2. ABNT2 keyboard layout
if [[ "${KB_LAYOUT:-us-intl}" == "br-abnt2" ]]; then
    sed -i 's/kb_layout = "us"/kb_layout = "br"/' "$HYPR_LUA"
    sed -i 's/kb_variant = "intl"/kb_variant = "abnt2"/' "$HYPR_LUA"
    ui_ok "Keyboard layout set to br (ABNT2) in $HYPR_LUA."
fi

# 3. System monitor widget (syswidget.py)
if [[ "${INSTALL_SYSWIDGET:-true}" == "false" ]]; then
    sed -i -E 's|^([[:space:]]*)(hl\.exec_cmd\("~/\.config/hypr/scripts/syswidget\.py"\))|\1-- \2|' "$HYPR_LUA"
    ui_ok "syswidget.py autostart commented out in $HYPR_LUA."
fi

# 4. Waybar mpris module
if [[ "${INSTALL_MPRIS:-true}" == "false" ]]; then
    sed -i 's/"mpris", //' "$WAYBAR_CFG"
    ui_ok "mpris module removed from $WAYBAR_CFG."
fi
