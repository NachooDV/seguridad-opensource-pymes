# 02. Laboratorio y línea base

## Requisitos del equipo anfitrión

- Virtualización activada en la BIOS/UEFI (Intel VT-x o AMD-V).
- Al menos 4 núcleos.
- 16 GB de RAM como mínimo; 32 GB para Wazuh.
- 150 GB de disco libre, preferiblemente SSD.
- VirtualBox 7.x sobre Windows o Linux.

## Máquinas virtuales

| VM | Sistema | Rol | RAM | vCPU | Disco |
|---|---|---|---|---|---|
| pfsense | pfSense CE | Firewall, enrutador e IDS | 2048 MB | 2 | 16 GB |
| srv1 | Ubuntu Server 24.04 | Servidor web y de archivos | 3072 MB | 2 | 25 GB + 20 GB |
| mon | Ubuntu Server 24.04 | Zabbix | 2048 MB | 2 | 25 GB |
| cli1 | Xubuntu 24.04 | Usuario y administración | 2048 MB | 2 | 20 GB |
| kali | Kali Linux | Atacante y auditor | 2048 MB | 2 | 40 GB |
| wazuh (opcional) | Ubuntu Server 24.04 | Wazuh todo en uno | 8192 MB | 4 | 50 GB |

Con 16 GB de RAM no enciendas todas las máquinas a la vez. Mantén `pfsense`, `srv1` y `cli1` como base; enciende `mon` o `kali` cuando las necesites.

## Redes de VirtualBox

| Zona | Red de VirtualBox | Dirección |
|---|---|---|
| WAN | Red NAT `lab-wan` | 10.0.2.0/24 (DHCP) |
| LAN | Red interna `lab-lan` | 192.168.10.0/24 |
| SRV | Red interna `lab-srv` | 192.168.20.0/24 |

Crea la red NAT `lab-wan` en `Herramientas > Red > Redes NAT`. Las redes internas se crean escribiendo el mismo nombre en el adaptador de cada máquina.

## Orden de montaje

1. Crear la red NAT y las redes internas.
2. Instalar pfSense con tres adaptadores.
3. Instalar srv1, mon y cli1.
4. Importar Kali y configurar sus dos adaptadores.
5. Verificar conectividad.
6. Tomar una instantánea `base-limpia` de cada VM.
7. Medir la línea base con Nmap y Lynis.

## Línea base con Nmap

Desde Kali, con el adaptador LAN activo:

```bash
mkdir -p ~/linea-base && cd ~/linea-base

# Hosts que responden en la red de servidores
nmap -sn 192.168.20.0/24 -oA descubrimiento-srv

# Todos los puertos TCP de srv1
sudo nmap -sS -sV -O -p- -T4 -oA srv1-base 192.168.20.10

# Puertos UDP más comunes
sudo nmap -sU --top-ports 50 -oA srv1-udp-base 192.168.20.10

# Exposición de la WAN de pfSense
sudo nmap -sS -sV -p- -T4 -oA pfsense-wan-base IP_WAN_PFSENSE
```

También puedes usar [`../scripts/linea-base-nmap.sh`](../scripts/linea-base-nmap.sh).

## Línea base con Lynis

En srv1 y mon:

```bash
sudo apt install -y git
git clone https://github.com/CISOfy/lynis
cd lynis
sudo ./lynis audit system --quick

sudo grep '^hardening_index' /var/log/lynis-report.dat
sudo grep -c '^warning\[\]' /var/log/lynis-report.dat
sudo grep -c '^suggestion\[\]' /var/log/lynis-report.dat

sudo cp /var/log/lynis-report.dat ~/lynis-base-$(hostname).dat
sudo cp /var/log/lynis.log ~/lynis-base-$(hostname).log
```

También puedes usar [`../scripts/verificar-lynis.sh`](../scripts/verificar-lynis.sh).

## Qué registrar

| Dato | Dónde |
|---|---|
| Puertos abiertos antes y después | Salidas `.nmap`, `.gnmap` y `.xml` |
| Hardening index inicial y final | `lynis-report.dat` |
| Advertencias y sugerencias | `lynis-report.dat` |
| Capturas de topología y ACL | `evidencias/` |
| Cambios aplicados | `docs/06-pruebas-y-resultados.md` |

## Instantáneas

Antes de medir, toma una instantánea llamada `base-limpia` de cada máquina. Antes de un cambio grande, toma otra instantánea. Es tu red de seguridad si algo falla.
