#!/usr/bin/env bash
# endurecer-ubuntu.sh
# Endurecimiento base para Ubuntu Server 22.04/24.04 en un laboratorio aislado.
#
# Uso:
#   sudo SSH_USER=labadmin ADMIN_IP=192.168.10.20 MON_IP=192.168.20.11 \
#     ./endurecer-ubuntu.sh --role srv
#   sudo SSH_USER=labadmin ADMIN_IP=192.168.10.20 \
#     ./endurecer-ubuntu.sh --role mon
#
# Opciones:
#   --role srv|mon     Rol del servidor (por defecto: srv)
#   --remove-samba     Elimina Samba (útil en el laboratorio)
#   --yes              No pide confirmación
#
# ADVERTENCIA: revisa cada cambio antes de usarlo en producción.
# No ejecutes este script si no tienes una llave SSH configurada para el usuario.

set -euo pipefail
export NEEDRESTART_MODE=a

ROLE="srv"
ASSUME_YES="no"
REMOVE_SAMBA="no"
SSH_USER="${SSH_USER:-labadmin}"
ADMIN_IP="${ADMIN_IP:-192.168.10.20}"
MON_IP="${MON_IP:-192.168.20.11}"
BACKUP_DIR="/root/hardening-backup-$(date +%Y%m%d-%H%M%S)"

usage() {
  cat <<'EOF'
Uso: sudo SSH_USER=labadmin ADMIN_IP=192.168.10.20 ./endurecer-ubuntu.sh [--role srv|mon] [--remove-samba] [--yes]

  --role srv|mon   Rol del servidor (por defecto: srv)
  --remove-samba   Elimina Samba y sus dependencias
  --yes            No solicita confirmación
  -h, --help       Muestra esta ayuda
EOF
}

log() { printf '[%s] %s\n' "$(date +%H:%M:%S)" "$*"; }
die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

while [[ $# -gt 0 ]]; do
  case "$1" in
    --role) ROLE="${2:-}"; shift 2 ;;
    --remove-samba) REMOVE_SAMBA="yes"; shift ;;
    --yes|-y) ASSUME_YES="yes"; shift ;;
    -h|--help) usage; exit 0 ;;
    *) die "Opción desconocida: $1" ;;
  esac
done

[[ $EUID -eq 0 ]] || die "Ejecuta con sudo."
[[ "$ROLE" == "srv" || "$ROLE" == "mon" ]] || die "Rol inválido: $ROLE (usa srv o mon)."
id "$SSH_USER" >/dev/null 2>&1 || die "El usuario $SSH_USER no existe."
[[ -s "/home/$SSH_USER/.ssh/authorized_keys" ]] || die "El usuario $SSH_USER no tiene authorized_keys. Configura la llave SSH antes de desactivar la contraseña."

if [[ "$ASSUME_YES" != "yes" ]]; then
  cat <<EOF
Se aplicarán cambios de endurecimiento en $(hostname) con rol $ROLE.
Usuario SSH: $SSH_USER
IP administradora: $ADMIN_IP
IP de monitoreo: $MON_IP
Backup de configuraciones: $BACKUP_DIR

¿Continuar? [s/N]
EOF
  read -r answer
  [[ "$answer" =~ ^[sS]$ ]] || { log "Cancelado."; exit 1; }
fi

mkdir -p "$BACKUP_DIR"
for f in /etc/ssh/sshd_config /etc/security/pwquality.conf /etc/login.defs /etc/apache2/conf-available/security.conf; do
  if [[ -f "$f" ]]; then
    cp -a "$f" "$BACKUP_DIR/$(basename "$f")"
  fi
done

log "Actualizando paquetes..."
apt-get update
DEBIAN_FRONTEND=noninteractive apt-get -y full-upgrade
DEBIAN_FRONTEND=noninteractive apt-get install -y \
  unattended-upgrades ufw libpam-pwquality auditd debsums apt-show-versions libpam-tmpdir

log "Configurando actualizaciones automáticas..."
cat >/etc/apt/apt.conf.d/20auto-upgrades <<'EOF'
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
EOF

log "Configurando SSH..."
cat >/etc/ssh/sshd_config.d/99-hardening.conf <<EOF
PermitRootLogin no
PasswordAuthentication no
PubkeyAuthentication yes
MaxAuthTries 3
LoginGraceTime 30
X11Forwarding no
AllowUsers $SSH_USER
ClientAliveInterval 300
ClientAliveCountMax 2
AllowTcpForwarding no
AllowAgentForwarding no
EOF
if ! sshd -t; then
  rm -f /etc/ssh/sshd_config.d/99-hardening.conf
  die "sshd_config inválido. Se eliminó el archivo de endurecimiento."
fi
systemctl restart ssh

log "Configurando UFW..."
ufw --force reset
ufw default deny incoming
ufw default allow outgoing
ufw allow from "$ADMIN_IP" to any port 22 proto tcp comment 'SSH administracion'
if [[ "$ROLE" == "srv" ]]; then
  ufw allow 80/tcp comment 'HTTP'
  ufw allow 443/tcp comment 'HTTPS'
  ufw allow from "$MON_IP" to any port 10050 proto tcp comment 'Zabbix agent'
else
  ufw allow from "$ADMIN_IP" to any port 8080 proto tcp comment 'Zabbix web'
fi
ufw --force enable
ufw status verbose

log "Configurando política de contraseñas..."
if grep -qE '^[[:space:]]*#?[[:space:]]*minlen' /etc/security/pwquality.conf; then
  sed -i -E 's/^[[:space:]]*#?[[:space:]]*minlen.*/minlen = 12/' /etc/security/pwquality.conf
else
  echo 'minlen = 12' >>/etc/security/pwquality.conf
fi
if grep -qE '^[[:space:]]*#?[[:space:]]*minclass' /etc/security/pwquality.conf; then
  sed -i -E 's/^[[:space:]]*#?[[:space:]]*minclass.*/minclass = 3/' /etc/security/pwquality.conf
else
  echo 'minclass = 3' >>/etc/security/pwquality.conf
fi
sed -i 's/^PASS_MAX_DAYS.*/PASS_MAX_DAYS 90/' /etc/login.defs
sed -i 's/^UMASK.*/UMASK 027/' /etc/login.defs

log "Aplicando parámetros del kernel..."
cat >/etc/sysctl.d/99-hardening.conf <<'EOF'
net.ipv4.conf.all.rp_filter = 1
net.ipv4.conf.default.rp_filter = 1
net.ipv4.conf.all.accept_redirects = 0
net.ipv4.conf.default.accept_redirects = 0
net.ipv4.conf.all.send_redirects = 0
net.ipv4.conf.all.accept_source_route = 0
net.ipv4.tcp_syncookies = 1
net.ipv4.icmp_echo_ignore_broadcasts = 1
net.ipv6.conf.all.accept_redirects = 0
kernel.randomize_va_space = 2
fs.protected_hardlinks = 1
fs.protected_symlinks = 1
EOF
sysctl --system

if systemctl list-unit-files | grep -q '^apache2.service'; then
  log "Endureciendo Apache..."
  sed -i 's/^ServerTokens.*/ServerTokens Prod/' /etc/apache2/conf-available/security.conf
  sed -i 's/^ServerSignature.*/ServerSignature Off/' /etc/apache2/conf-available/security.conf
  sed -i 's/^TraceEnable.*/TraceEnable Off/' /etc/apache2/conf-available/security.conf
  apache2ctl configtest
  systemctl reload apache2
fi

log "Habilitando auditoría..."
systemctl enable --now auditd || log "ADVERTENCIA: auditd no pudo iniciarse."
aa-status || true

if [[ "$REMOVE_SAMBA" == "yes" ]]; then
  log "Eliminando Samba..."
  systemctl disable --now smbd nmbd 2>/dev/null || true
  DEBIAN_FRONTEND=noninteractive apt-get -y purge samba samba-common
  apt-get -y autoremove
fi

log "Endurecimiento aplicado."
log "Backup de configuraciones: $BACKUP_DIR"
log "Siguiente paso: ejecuta scripts/verificar-lynis.sh y revisa los hallazgos."
