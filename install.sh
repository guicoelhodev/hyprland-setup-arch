#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export REPO_DIR

# shellcheck source=scripts/lib/ui.sh
source "$REPO_DIR/scripts/lib/ui.sh"
# shellcheck source=scripts/lib/backup.sh
source "$REPO_DIR/scripts/lib/backup.sh"

ui_banner
printf "This installer sets up a minimalist Hyprland environment on Arch Linux.\n"
printf "%sYou will configure everything upfront, confirm once, and let it run automatically.%s\n" "$DIM" "$RESET"

# shellcheck source=scripts/01-preflight.sh
source "$REPO_DIR/scripts/01-preflight.sh"
# shellcheck source=scripts/02-configure.sh
source "$REPO_DIR/scripts/02-configure.sh"
# shellcheck source=scripts/03-install-packages.sh
source "$REPO_DIR/scripts/03-install-packages.sh"
# shellcheck source=scripts/04-dotfiles.sh
source "$REPO_DIR/scripts/04-dotfiles.sh"
# shellcheck source=scripts/05-services.sh
source "$REPO_DIR/scripts/05-services.sh"
