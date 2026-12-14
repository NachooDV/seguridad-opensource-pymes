# 01. Diseño y topología

## Principios

La arquitectura se apoya en defensa en profundidad, mínimo privilegio, segmentación, disponibilidad, simplicidad y replicabilidad. Ninguna herramienta resuelve el problema por sí sola: se combinan controles de perímetro, red, servidor, aplicación, datos y respaldo.

## Componentes

| Capa | Herramienta | Función |
|---|---|---|
| Perímetro | pfSense CE | Firewall, segmentación, VPN y reglas de flujo |
| Servidores | Ubuntu Server 24.04 LTS | Servicios web y de archivos, endurecimiento y auditoría |
| Detección | Suricata | IDS con reglas ET Open |
| Monitoreo | Zabbix 7.0 LTS | Disponibilidad, métricas y alertas |
| Antimalware | ClamAV | Escaneo programado |
| Respaldos | restic | Copias cifradas y restauración verificable |
| Acceso | Fail2ban / SSH con llave | Bloqueo de fuerza bruta |
| Auditoría | Lynis / Nmap | Hardening y puertos expuestos |

## Topología

![Topología del laboratorio](../evidencias/topologia-packet-tracer.png)

El laboratorio simula una organización pequeña con tres zonas:

- **WAN:** internet y atacante.
- **LAN:** usuarios y administración.
- **SRV:** servidores y monitoreo.

Todo el tráfico entre zonas pasa por pfSense, que aplica la matriz de flujos.

## Direccionamiento

| Zona | Red | Equipo | Dirección |
|---|---|---|---|
| WAN | 10.0.2.0/24 (NAT) | pfSense `em0` | DHCP |
| WAN | 10.0.2.0/24 (NAT) | Kali `eth0` | DHCP |
| LAN | 192.168.10.0/24 | pfSense `em1` | 192.168.10.1 |
| LAN | 192.168.10.0/24 | cli1 | 192.168.10.20 |
| LAN | 192.168.10.0/24 | Kali `eth1` | 192.168.10.30 |
| SRV | 192.168.20.0/24 | pfSense `em2` | 192.168.20.1 |
| SRV | 192.168.20.0/24 | srv1 | 192.168.20.10 |
| SRV | 192.168.20.0/24 | mon | 192.168.20.11 |
| SRV | 192.168.20.0/24 | Wazuh (opcional) | 192.168.20.12 |

## Matriz de flujos

| Origen | Destino | Servicio | Acción |
|---|---|---|---|
| Internet (WAN) | LAN y SRV | Cualquiera | Bloquear |
| LAN | SRV (srv1) | TCP 80 y 443 | Permitir |
| cli1 | srv1 | TCP 22 | Permitir |
| cli1 | mon | TCP 8080 | Permitir |
| cli1 | pfSense | TCP 443 | Permitir |
| LAN | Internet | TCP 80, 443, 53; UDP 53 y 123 | Permitir |
| SRV | Internet | TCP 80, 443, 53; UDP 53 y 123 | Permitir |
| SRV | LAN | Cualquiera | Bloquear |
| mon | srv1 | TCP 10050 | Permitir |

## Packet Tracer

El diseño lógico se representa con:

- 1 router 2911 (FW-SIM).
- 2 switches 2960.
- 1 PC de usuario.
- 1 PC atacante.
- srv1 y mon.

Las ACL `LAN-IN`, `SRV-IN` y `WAN-IN` implementan la matriz de flujos:

![ACL del router FW-SIM](../evidencias/acl-fw-sim.png)

La validación de diseño busca comprobar que:

1. El usuario accede a la web de srv1.
2. El administrador se conecta por SSH.
3. El atacante no alcanza la red interna.
4. srv1 no inicia tráfico hacia la LAN.

Packet Tracer no ejecuta Suricata, Zabbix ni restic. La simulación sirve para validar direccionamiento, rutas y ACL antes de configurar pfSense.
