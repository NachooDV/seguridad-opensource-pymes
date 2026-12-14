# 06. Pruebas y resultados

Esta sección se completa durante la ejecución del laboratorio. No inventes resultados: registra la fecha, la hora, la herramienta y la evidencia de cada prueba.

## Plan de pruebas T01-T10

| ID | Prueba | Cómo se hace | Resultado esperado | ¿Cumple? |
|---|---|---|---|---|
| T01 | Exposición desde la WAN | `sudo nmap -sS -sV -p- -oA t01 IP_WAN_PFSENSE` desde Kali | Puertos filtrados o cerrados | |
| T02 | Exposición de srv1 desde la LAN | `sudo nmap -sS -sV -p- -oA t02 192.168.20.10` | Solo 80 y 443 abiertos | |
| T03 | SSH desde equipo no autorizado | `ssh labadmin@192.168.20.10` desde Kali | Sin respuesta | |
| T04 | SSH con contraseña | `ssh -o PubkeyAuthentication=no labadmin@192.168.20.10` desde cli1 | `Permission denied (publickey)` | |
| T05 | Segmentación | `ping -c 2 192.168.10.20` desde srv1 | Bloqueado | |
| T06 | Detección de escaneos y ataques | Ejecutar A01-A10 | Alertas en Suricata | |
| T07 | Detección de malware | `clamscan` sobre EICAR | `Eicar-Signature FOUND` | |
| T08 | Alerta de servicio caído | Detener Apache 3 veces y medir Zabbix | Problema en menos de 5 minutos | |
| T09 | Restauración de respaldo | `time restic restore latest` | Restauración en menos de 1 hora | |
| T10 | Endurecimiento | Lynis en srv1 y mon | Índice mayor que la línea base | |

## Ataques simulados A01-A10

Todos se ejecutan desde Kali, con el adaptador LAN activo, solo contra el laboratorio.

| ID | Ataque | Comando | ¿Detectado? | Herramienta / hora |
|---|---|---|---|---|
| A01 | Escaneo SYN completo | `sudo nmap -sS -p- 192.168.20.10` | | |
| A02 | Detección de versiones | `sudo nmap -sV -p 1-1000 192.168.20.10` | | |
| A03 | Escaneo agresivo | `sudo nmap -A -p 80 192.168.20.10` | | |
| A04 | Scripts de vulnerabilidades | `sudo nmap --script vuln -p 80 192.168.20.10` | | |
| A05 | Escaneo UDP | `sudo nmap -sU --top-ports 20 192.168.20.10` | | |
| A06 | Barrido de red | `nmap -sn 192.168.20.0/24` | | |
| A07 | Escáner web | `nikto -h http://192.168.20.10` | | |
| A08 | Búsqueda de directorios | `dirb http://192.168.20.10` | | |
| A09 | Fuerza bruta SSH | Bucle de intentos fallidos desde cli1 | | |
| A10 | Archivo EICAR | `clamscan` sobre el archivo en srv1 | | |

## Tiempo de alerta de Zabbix (T08)

```bash
# En srv1, repetir 3 veces
date +%T ; sudo systemctl stop apache2
# Anotar la hora en que aparece el problema en Zabbix > Monitoring > Problems
sudo systemctl start apache2
```

El tiempo de alerta es la diferencia entre ambas horas. Calcula el promedio de las tres mediciones.

## Fórmulas de los indicadores

| Indicador | Fórmula |
|---|---|
| Hallazgos corregidos | `(iniciales − finales) / iniciales × 100` |
| Puertos innecesarios eliminados | `(iniciales − finales) / iniciales × 100` |
| Mejora del hardening index | `índice final − índice inicial` |
| Ataques simulados detectados | `detectados / 10 × 100` |
| Tiempo medio de alerta | promedio de las 3 mediciones |
| Tiempo de restauración | resultado de `time restic restore` |

## Tabla de resultados

| Indicador | Línea base | Después fase 3 | Final fase 7 | Meta |
|---|---|---|---|---|
| Hardening index de srv1 | | | | ≥ +20 puntos |
| Hallazgos totales | | | | ≥ 80% corregidos |
| Puertos innecesarios abiertos | | | | 100% eliminados |
| Ataques detectados (de 10) | No aplica | | | ≥ 90% |
| Tiempo de alerta en Zabbix | No aplica | | | < 5 minutos |
| Restauración de respaldo | No aplica | | | < 1 hora |

## Registro de cambios

Crea `docs/registro-de-cambios.md` o usa esta plantilla:

```markdown
## 2026-12-20 - srv1 - Eliminación de Samba

- Motivo: puertos 139 y 445 abiertos sin necesidad (hallazgo de Nmap).
- Comando: sudo apt purge -y samba samba-common
- Resultado: puertos cerrados; hardening index de 58 a 61.
- Evidencia: evidencias/03-nmap-despues.txt
```

## Evidencias

Guarda las capturas y salidas en [`../evidencias/`](../evidencias/) con nombres claros:

- `01-topologia.png`
- `02-acl.png`
- `03-nmap-linea-base.txt`
- `04-lynis-linea-base.txt`
- `05-suricata-alertas.png`
- `06-zabbix-problema.png`
- `07-clamav-eicar.png`
- `08-restic-restauracion.txt`
- `09-fail2ban-bloqueo.png`
- `10-lynis-final.txt`

No incluyas datos personales, contraseñas ni direcciones IP públicas.
