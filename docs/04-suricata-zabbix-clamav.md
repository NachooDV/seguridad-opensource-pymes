# 04. Suricata, Zabbix y ClamAV

## Parte A: Suricata

### Plan A: paquete de pfSense

1. `System > Package Manager > Available Packages` → instalar `suricata`.
2. `Services > Suricata > Global Settings`:
   - Instalar reglas ET Open.
   - Actualización cada 12 horas.
   - Activar `Live Rule Swap on Update`.
3. `Updates` → actualizar reglas.
4. `Interfaces` → agregar LAN y WAN:
   - `Enable`.
   - `Send Alerts to System Log`.
   - `Block Offenders` desactivado (modo IDS).
   - Perfil `Medium`.
5. `Categories` → activar solo las necesarias:
   - `emerging-scan`
   - `emerging-exploit`
   - `emerging-malware`
   - `emerging-web_server`
   - `emerging-attack_response`

### Plan B: Suricata en Ubuntu

```bash
sudo add-apt-repository -y ppa:oisf/suricata-stable
sudo apt update
sudo apt install -y suricata
ip -br a
sudo nano /etc/suricata/suricata.yaml
```

En `suricata.yaml`:

```yaml
vars:
  address-groups:
    HOME_NET: "[192.168.20.0/24]"

af-packet:
  - interface: enp0s3
```

```bash
sudo suricata-update
sudo systemctl enable --now suricata
sudo tail -f /var/log/suricata/fast.log
```

### Prueba de detección

```bash
# Desde Kali, con el adaptador LAN activo
sudo nmap -sS -sV -A -p 1-1000 192.168.20.10
curl http://testmynids.org/uid/index.html
```

Revisa las alertas en `Services > Suricata > Alerts` o en `fast.log`. Un escaneo SYN simple puede no generar alerta; los escaneos con `-sV` o `-A` suelen disparar reglas.

## Parte B: Zabbix en mon

### Instalación

```bash
sudo apt update && sudo apt -y full-upgrade

wget https://repo.zabbix.com/zabbix/7.0/ubuntu/pool/main/z/zabbix-release/zabbix-release_latest+ubuntu24.04_all.deb
sudo dpkg -i zabbix-release_latest+ubuntu24.04_all.deb
sudo apt update

sudo apt install -y postgresql
sudo apt install -y zabbix-server-pgsql zabbix-frontend-php php8.3-pgsql \
  zabbix-nginx-conf zabbix-sql-scripts zabbix-agent2
```

### Base de datos

```bash
sudo -u postgres createuser --pwprompt zabbix
sudo -u postgres createdb -O zabbix zabbix
zcat /usr/share/zabbix-sql-scripts/postgresql/server.sql.gz | sudo -u zabbix psql zabbix
```

Edita:

```bash
sudo nano /etc/zabbix/zabbix_server.conf   # DBPassword=...
sudo nano /etc/zabbix/nginx.conf          # listen 8080; server_name _;
sudo systemctl restart zabbix-server zabbix-agent2 nginx php8.3-fpm
sudo systemctl enable zabbix-server zabbix-agent2 nginx php8.3-fpm
```

Abre `http://192.168.20.11:8080` desde cli1 y sigue el asistente. Cambia la contraseña inicial de `Admin`.

### Agente en srv1

```bash
sudo apt install -y zabbix-agent2
sudo nano /etc/zabbix/zabbix_agent2.conf
# Server=192.168.20.11
# ServerActive=192.168.20.11
# Hostname=srv1
sudo systemctl enable --now zabbix-agent2
```

En el panel: `Data collection > Hosts > Create host`. Nombre `srv1`, plantilla `Linux by Zabbix agent`, grupo `Linux servers`, interfaz Agent `192.168.20.10:10050`.

Para pfSense crea un host con la plantilla `ICMP Ping` y la IP `192.168.20.1`.

### Alerta de servicio

En el host srv1:

- Item: `Apache HTTP`, tipo Zabbix agent, clave `net.tcp.service[http,,80]`, intervalo 30 s.
- Trigger: `Apache caído en srv1`, severidad High, expresión `last(/srv1/net.tcp.service[http,,80])=0`.

Prueba:

```bash
sudo systemctl stop apache2
# espera la alerta en Monitoring > Problems
sudo systemctl start apache2
```

## Parte C: ClamAV en srv1

```bash
sudo apt install -y clamav
sudo systemctl stop clamav-freshclam
sudo freshclam
sudo systemctl enable --now clamav-freshclam

sudo clamscan -r --infected --log=/var/log/clamav/scan-manual.log /home /var/www /srv
```

Prueba con EICAR:

```bash
wget https://secure.eicar.org/eicar.com.txt -O /tmp/eicar.com.txt
clamscan /tmp/eicar.com.txt   # debe decir: Eicar-Signature FOUND
rm /tmp/eicar.com.txt
```

Escaneo diario a las 2:00:

```bash
sudo crontab -e
# 0 2 * * * /usr/bin/clamscan -r --infected --log=/var/log/clamav/scan-diario.log /home /var/www /srv > /dev/null 2>&1
```

> Instala solo `clamav`, no `clamav-daemon`, para evitar el consumo de memoria del demonio.
