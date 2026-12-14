# 03. pfSense y endurecimiento de Ubuntu

## Parte A: pfSense

### Configuración básica

1. Entra a `https://192.168.10.1` desde cli1.
2. Cambia la contraseña de `admin`.
3. En `System > General Setup` configura nombre `pfsense-lab`, dominio `lab.local` y zona horaria `America/Santiago`.
4. En `System > Advanced > Admin Access` deja SSH desactivado y acceso web solo por HTTPS.
5. Verifica que el DNS Resolver esté habilitado.

### Alias

| Alias | Tipo | Valores |
|---|---|---|
| `WEB_PORTS` | Ports | 80, 443 |
| `INTERNET_PORTS` | Ports | 53, 80, 123, 443 |
| `SRV1` | Host | 192.168.20.10 |
| `MON` | Host | 192.168.20.11 |
| `CLI1` | Host | 192.168.10.20 |

### Reglas LAN (en orden)

| # | Acción | Origen | Destino | Puerto | Descripción |
|---|---|---|---|---|---|
| 1 | Pass | CLI1 | SRV1 | TCP 22 | Administración SSH |
| 2 | Pass | CLI1 | MON | TCP 8080 | Panel de Zabbix |
| 3 | Pass | LAN net | SRV1 | WEB_PORTS | Acceso web de usuarios |
| 4 | Block (log) | LAN net | SRV net | cualquiera | Bloquear el resto hacia servidores |
| 5 | Pass | LAN net | This Firewall | TCP 443 | Administración de pfSense |
| 6 | Pass | LAN net | any | INTERNET_PORTS (TCP/UDP) | Salida a internet |

### Reglas SRV (en orden)

| # | Acción | Origen | Destino | Puerto | Descripción |
|---|---|---|---|---|---|
| 1 | Pass | SRV net | This Firewall | TCP/UDP 53 y UDP 123 | DNS y hora |
| 2 | Block (log) | SRV net | LAN net | cualquiera | Los servidores no inician conexiones hacia usuarios |
| 3 | Pass | SRV net | any | INTERNET_PORTS (TCP/UDP) | Actualizaciones |

No agregues reglas de entrada en WAN: todo se bloquea por defecto.

### Verificación

```bash
# Desde cli1 (debe funcionar)
curl -I http://192.168.20.10
ssh labadmin@192.168.20.10

# Desde srv1 (debe fallar)
ping -c 2 192.168.10.20

# Desde srv1 (debe funcionar)
sudo apt update
```

Si algo falla, revisa `Status > System Logs > Firewall` para identificar la regla que bloqueó el tráfico.

> No subas el respaldo XML de pfSense al repositorio. Contiene contraseñas, claves y certificados.

## Parte B: endurecimiento de Ubuntu Server

Puedes aplicar los cambios con [`../scripts/endurecer-ubuntu.sh`](../scripts/endurecer-ubuntu.sh) o paso a paso.

### Actualizaciones automáticas

```bash
sudo apt update && sudo apt -y full-upgrade
sudo apt install -y unattended-upgrades
sudo dpkg-reconfigure -plow unattended-upgrades
```

### SSH con llave

```bash
# En cli1
ssh-keygen -t ed25519 -C "labadmin@cli1"
ssh-copy-id labadmin@192.168.20.10
ssh labadmin@192.168.20.10
```

En srv1 y mon:

```bash
sudo tee /etc/ssh/sshd_config.d/99-hardening.conf > /dev/null <<'EOF'
PermitRootLogin no
PasswordAuthentication no
PubkeyAuthentication yes
MaxAuthTries 3
LoginGraceTime 30
X11Forwarding no
AllowUsers labadmin
ClientAliveInterval 300
ClientAliveCountMax 2
AllowTcpForwarding no
AllowAgentForwarding no
EOF
sudo sshd -t && sudo systemctl restart ssh
```

### UFW

```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow from 192.168.10.20 to any port 22 proto tcp
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw allow from 192.168.20.11 to any port 10050 proto tcp
sudo ufw enable
sudo ufw status verbose
```

En mon cambia las reglas: SSH desde cli1 y panel de Zabbix (8080) desde cli1.

### Política de contraseñas

```bash
sudo apt install -y libpam-pwquality
sudo sed -i -E 's/^[[:space:]]*#?[[:space:]]*minlen.*/minlen = 12/' /etc/security/pwquality.conf
sudo sed -i -E 's/^[[:space:]]*#?[[:space:]]*minclass.*/minclass = 3/' /etc/security/pwquality.conf
sudo sed -i 's/^PASS_MAX_DAYS.*/PASS_MAX_DAYS 90/' /etc/login.defs
sudo sed -i 's/^UMASK.*/UMASK 027/' /etc/login.defs
```

### Parámetros del kernel

```bash
sudo tee /etc/sysctl.d/99-hardening.conf > /dev/null <<'EOF'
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
sudo sysctl --system
```

### Apache

```bash
sudo sed -i 's/^ServerTokens.*/ServerTokens Prod/' /etc/apache2/conf-available/security.conf
sudo sed -i 's/^ServerSignature.*/ServerSignature Off/' /etc/apache2/conf-available/security.conf
sudo sed -i 's/^TraceEnable.*/TraceEnable Off/' /etc/apache2/conf-available/security.conf
sudo apache2ctl configtest
sudo systemctl reload apache2
```

### Auditoría y AppArmor

```bash
sudo apt install -y auditd
sudo systemctl enable --now auditd
sudo aa-status
timedatectl
```

### Servicios innecesarios

```bash
sudo ss -tulpen
sudo systemctl disable --now smbd nmbd
sudo apt purge -y samba samba-common
sudo apt autoremove -y
sudo ss -tulpen
```

### Primera revisión con Lynis

```bash
cd ~/lynis && sudo ./lynis audit system --quick
sudo grep '^hardening_index' /var/log/lynis-report.dat
```

No esperes el valor final todavía: aún quedan fases por implementar.
