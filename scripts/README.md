# Scripts

Todos los scripts están pensados para un laboratorio aislado con Ubuntu Server 24.04 LTS. Revisa cada uno antes de ejecutarlo y adapta las variables a tu entorno.

| Script | Qué hace | Requisitos |
|---|---|---|
| `endurecer-ubuntu.sh` | Aplica actualizaciones, SSH con llave, UFW, política de contraseñas, sysctl, Apache y auditoría. | Ubuntu Server, `sudo`, llave SSH configurada |
| `respaldo-restic.sh` | Ejecuta un respaldo cifrado, aplica retención y verifica el repositorio. | restic, repositorio y clave |
| `verificar-lynis.sh` | Ejecuta Lynis, extrae el hardening index y guarda los reportes. | Lynis |
| `linea-base-nmap.sh` | Ejecuta escaneos de descubrimiento, TCP y UDP. | Nmap, `sudo` para `-O` |

## Uso rápido

```bash
# Endurecimiento en srv1
sudo SSH_USER=labadmin ADMIN_IP=192.168.10.20 MON_IP=192.168.20.11 \
  bash scripts/endurecer-ubuntu.sh --role srv

# Endurecimiento en mon
sudo SSH_USER=labadmin ADMIN_IP=192.168.10.20 \
  bash scripts/endurecer-ubuntu.sh --role mon

# Respaldo
sudo bash scripts/respaldo-restic.sh

# Auditoría
sudo bash scripts/verificar-lynis.sh

# Línea base
bash scripts/linea-base-nmap.sh
```

## Convenciones

- `set -euo pipefail` en todos los scripts.
- Variables por entorno o por archivo de configuración, nunca secretos en el código.
- Mensajes claros y salida legible.
- Sin `sudo` innecesario dentro de los scripts.
