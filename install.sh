#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export REPO_DIR

# shellcheck source=scripts/lib/ui.sh
source "$REPO_DIR/scripts/lib/ui.sh"
# shellcheck source=scripts/lib/backup.sh
source "$REPO_DIR/scripts/lib/backup.sh"

ui_banner
printf "This installer sets up a minimalist Hyprland environment on Arch Linux step by step.\n"
printf "%sExisting files in ~/.config will be backed up before copying.%s\n" "$DIM" "$RESET"

# shellcheck source=scripts/01-preflight.sh
source "$REPO_DIR/scripts/01-preflight.sh"
# shellcheck source=scripts/02-gpu.sh
source "$REPO_DIR/scripts/02-gpu.sh"
# shellcheck source=scripts/03-packages.sh
source "$REPO_DIR/scripts/03-packages.sh"
# shellcheck source=scripts/04-optional.sh
source "$REPO_DIR/scripts/04-optional.sh"
# shellcheck source=scripts/05-dotfiles.sh
source "$REPO_DIR/scripts/05-dotfiles.sh"
# shellcheck source=scripts/06-services.sh
source "$REPO_DIR/scripts/06-services.sh"
