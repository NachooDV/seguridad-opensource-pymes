#!/usr/bin/env bash
# respaldo-restic.sh
# Respaldo cifrado, retención y verificación con restic.
#
# Uso:
#   sudo bash scripts/respaldo-restic.sh
#
# Variables (se pueden definir en /etc/respaldo-restic.env):
#   REPO   Ruta del repositorio restic (por defecto /mnt/respaldos/repo)
#   CLAVE  Archivo con la clave del repositorio (por defecto /root/.restic/clave)
#   LOG    Archivo de log (por defecto /var/log/respaldo.log)
#   PATHS  Rutas a respaldar (por defecto "/etc /var/www /home")

set -euo pipefail

ENV_FILE="${ENV_FILE:-/etc/respaldo-restic.env}"
if [[ -f "$ENV_FILE" ]]; then
  # shellcheck disable=SC1090
  source "$ENV_FILE"
fi

REPO="${REPO:-/mnt/respaldos/repo}"
CLAVE="${CLAVE:-/root/.restic/clave}"
LOG="${LOG:-/var/log/respaldo.log}"
PATHS="${PATHS:-/etc /var/www /home}"

log() { printf '%s %s\n' "$(date '+%F %T')" "$*" | tee -a "$LOG"; }
die() { log "ERROR: $*"; exit 1; }
trap 'log "ERROR: el respaldo falló en la línea $LINENO"' ERR

[[ $EUID -eq 0 ]] || die "Ejecuta con sudo."
command -v restic >/dev/null 2>&1 || die "restic no está instalado."
[[ -d "$REPO" ]] || die "No existe el repositorio: $REPO"
[[ -r "$CLAVE" ]] || die "No se puede leer la clave: $CLAVE"

perms=$(stat -c '%a' "$CLAVE")
if [[ ! "$perms" =~ ^[0-7]00$ ]]; then
  log "ADVERTENCIA: permisos de $CLAVE son $perms; se recomienda 600."
fi

log "== Inicio del respaldo =="
# shellcheck disable=SC2086
restic -r "$REPO" --password-file "$CLAVE" backup $PATHS
restic -r "$REPO" --password-file "$CLAVE" forget \
  --keep-daily 7 --keep-weekly 4 --keep-monthly 6 --prune
restic -r "$REPO" --password-file "$CLAVE" check
log "== Fin del respaldo =="
