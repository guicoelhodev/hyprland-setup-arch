#!/usr/bin/env bash
# Helper for copying dotfiles with automatic backups

BACKUP_TIMESTAMP="${BACKUP_TIMESTAMP:-$(date +%Y%m%d-%H%M%S)}"
BACKUPS_CREATED=0

copy_with_backup() {
    local src="$1"
    local dst="$2"

    if [[ ! -e "$src" && ! -L "$src" ]]; then
        ui_error "Source not found: $src"
        return 1
    fi

    mkdir -p "$(dirname "$dst")"

    if [[ -e "$dst" || -L "$dst" ]]; then
        local backup_path="${dst}.bak.${BACKUP_TIMESTAMP}"
        mv "$dst" "$backup_path"
        BACKUPS_CREATED=$((BACKUPS_CREATED + 1))
        ui_warn "Backup created: $backup_path"
    fi

    cp -a "$src" "$dst"
    ui_ok "Copied: $dst"
}
