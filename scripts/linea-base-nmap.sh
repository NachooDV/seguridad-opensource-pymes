#!/usr/bin/env bash
# linea-base-nmap.sh
# Escaneos de línea base con Nmap. Ejecutar solo en el laboratorio.
#
# Uso:
#   bash scripts/linea-base-nmap.sh
#
# Variables:
#   TARGET   IP del servidor (por defecto 192.168.20.10)
#   NET      Red a descubrir (por defecto 192.168.20.0/24)
#   OUT_DIR  Carpeta de salida (por defecto ./evidencias/nmap)

set -euo pipefail

TARGET="${TARGET:-192.168.20.10}"
NET="${NET:-192.168.20.0/24}"
OUT_DIR="${OUT_DIR:-./evidencias/nmap}"

command -v nmap >/dev/null 2>&1 || { echo "ERROR: Nmap no está instalado."; exit 1; }

NMAP_CMD=(nmap)
if [[ $EUID -ne 0 ]]; then
  NMAP_CMD=(sudo nmap)
fi

mkdir -p "$OUT_DIR"
ts=$(date +%Y%m%d-%H%M%S)

echo "ADVERTENCIA: usa este script solo en un laboratorio propio y aislado."
echo "Descubrimiento de hosts en $NET..."
"${NMAP_CMD[@]}" -sn "$NET" -oA "$OUT_DIR/descubrimiento-$ts"

echo "Escaneo TCP completo de $TARGET..."
"${NMAP_CMD[@]}" -sS -sV -O -p- -T4 -oA "$OUT_DIR/tcp-$ts" "$TARGET"

echo "Escaneo UDP de los puertos más comunes..."
"${NMAP_CMD[@]}" -sU --top-ports 50 -oA "$OUT_DIR/udp-$ts" "$TARGET"

echo "Listo. Archivos en $OUT_DIR"
