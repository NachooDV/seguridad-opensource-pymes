# pfSense: alias y reglas de referencia

## Interfaces

| Interfaz | Rol | Red |
|---|---|---|
| `em0` | WAN | 10.0.2.0/24 (NAT de VirtualBox) |
| `em1` | LAN | 192.168.10.1/24 |
| `em2` | SRV | 192.168.20.1/24 |

## Alias

| Alias | Tipo | Valores |
|---|---|---|
| `WEB_PORTS` | Ports | 80, 443 |
| `INTERNET_PORTS` | Ports | 53, 80, 123, 443 |
| `SRV1` | Host | 192.168.20.10 |
| `MON` | Host | 192.168.20.11 |
| `CLI1` | Host | 192.168.10.20 |

## Reglas LAN (en orden)

| # | Acción | Origen | Destino | Puerto | Descripción |
|---|---|---|---|---|---|
| 1 | Pass | CLI1 | SRV1 | TCP 22 | Administración SSH |
| 2 | Pass | CLI1 | MON | TCP 8080 | Panel de Zabbix |
| 3 | Pass | LAN net | SRV1 | WEB_PORTS | Acceso web de usuarios |
| 4 | Block (log) | LAN net | SRV net | cualquiera | Bloquear el resto hacia servidores |
| 5 | Pass | LAN net | This Firewall | TCP 443 | Administración de pfSense |
| 6 | Pass | LAN net | any | INTERNET_PORTS (TCP/UDP) | Salida a internet |

## Reglas SRV (en orden)

| # | Acción | Origen | Destino | Puerto | Descripción |
|---|---|---|---|---|---|
| 1 | Pass | SRV net | This Firewall | TCP/UDP 53 y UDP 123 | DNS y hora |
| 2 | Block (log) | SRV net | LAN net | cualquiera | Los servidores no inician conexiones hacia usuarios |
| 3 | Pass | SRV net | any | INTERNET_PORTS (TCP/UDP) | Actualizaciones |

## WAN

No agregues reglas de entrada. Todo lo que entra por la WAN se bloquea por defecto.

## Importante

No subas a GitHub el respaldo XML de pfSense (`config-pfsense*.xml`). Contiene contraseñas, claves y certificados. Documenta los cambios en este README o en un archivo sanitizado.
