# Reglas de UFW

## srv1

```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow from 192.168.10.20 to any port 22 proto tcp comment 'SSH administracion'
sudo ufw allow 80/tcp comment 'HTTP'
sudo ufw allow 443/tcp comment 'HTTPS'
sudo ufw allow from 192.168.20.11 to any port 10050 proto tcp comment 'Zabbix agent'
sudo ufw enable
sudo ufw status verbose
```

## mon

```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow from 192.168.10.20 to any port 22 proto tcp comment 'SSH administracion'
sudo ufw allow from 192.168.10.20 to any port 8080 proto tcp comment 'Zabbix web'
sudo ufw enable
sudo ufw status verbose
```

Ajusta las IP si tu laboratorio usa otro direccionamiento. Nunca habilites UFW sin haber permitido antes el acceso SSH desde tu equipo de administración.
