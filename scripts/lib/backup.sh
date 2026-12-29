#!/usr/bin/env bash
# Helper para cópia de dotfiles com backup automático

BACKUP_TIMESTAMP="${BACKUP_TIMESTAMP:-$(date +%Y%m%d-%H%M%S)}"
BACKUPS_CREATED=0

copy_with_backup() {
    local src="$1"
    local dst="$2"

    if [[ ! -e "$src" && ! -L "$src" ]]; then
        ui_error "Origem não encontrada: $src"
        return 1
    fi

    mkdir -p "$(dirname "$dst")"

    if [[ -e "$dst" || -L "$dst" ]]; then
        local backup_path="${dst}.bak.${BACKUP_TIMESTAMP}"
        mv "$dst" "$backup_path"
        BACKUPS_CREATED=$((BACKUPS_CREATED + 1))
        ui_warn "Backup criado: $backup_path"
    fi

    cp -a "$src" "$dst"
    ui_ok "Copiado: $dst"
}
