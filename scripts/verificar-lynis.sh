#!/usr/bin/env bash
# verificar-lynis.sh
# Ejecuta Lynis, extrae el hardening index y guarda los reportes.
#
# Uso:
#   sudo bash scripts/verificar-lynis.sh
#
# Variables:
#   OUT_DIR     Carpeta de salida (por defecto $HOME/lynis-reportes)
#   LYNIS_BIN   Ruta al binario de Lynis (opcional)

set -euo pipefail

OUT_DIR="${OUT_DIR:-$HOME/lynis-reportes}"
REPORT="/var/log/lynis-report.dat"
LOG="/var/log/lynis.log"

die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

[[ $EUID -eq 0 ]] || die "Ejecuta con sudo."

if [[ -n "${LYNIS_BIN:-}" ]]; then
  :
elif command -v lynis >/dev/null 2>&1; then
  LYNIS_BIN="lynis"
elif [[ -x "$HOME/lynis/lynis" ]]; then
  LYNIS_BIN="$HOME/lynis/lynis"
elif [[ -n "${SUDO_USER:-}" && -x "/home/$SUDO_USER/lynis/lynis" ]]; then
  LYNIS_BIN="/home/$SUDO_USER/lynis/lynis"
else
  die "Lynis no está instalado. Instálalo con: sudo apt install lynis, o clona https://github.com/CISOfy/lynis"
fi

mkdir -p "$OUT_DIR"
host=$(hostname -s)
stamp=$(date +%Y%m%d-%H%M%S)
base="$OUT_DIR/lynis-${host}-${stamp}"

echo "Ejecutando Lynis..."
"$LYNIS_BIN" audit system --quick || true

[[ -f "$REPORT" ]] || die "No se encontró $REPORT."

cp "$REPORT" "${base}.dat"
[[ -f "$LOG" ]] && cp "$LOG" "${base}.log"

index=$(grep '^hardening_index' "$REPORT" | tail -1 | cut -d= -f2 | tr -d ' ' || true)
warnings=$(grep -c '^warning\[\]' "$REPORT" || true)
suggestions=$(grep -c '^suggestion\[\]' "$REPORT" || true)

echo "Hardening index: ${index:-N/D}"
echo "Advertencias: ${warnings}"
echo "Sugerencias: ${suggestions}"
echo "Reporte: ${base}.dat"
