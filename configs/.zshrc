# -----------------------------------------------------
# Modular zshrc loader
# -----------------------------------------------------
# Put personal overrides in ~/.config/zshrc/custom/ or ~/.zshrc_custom

for f in ~/.config/zshrc/*; do
    if [ ! -d "$f" ]; then
        c="${f/.config\/zshrc/.config\/zshrc\/custom}"
        [[ -f "$c" ]] && source "$c" || source "$f"
    fi
done

if [ -f ~/.zshrc_custom ]; then
    source ~/.zshrc_custom
fi
