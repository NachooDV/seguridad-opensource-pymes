# Documentación

La guía está organizada en el mismo orden en que se implementa el laboratorio. Si es tu primera vez, empieza por `00-introduccion.md` y sigue la secuencia.

| Documento | Contenido |
|---|---|
| [`00-introduccion.md`](00-introduccion.md) | Propósito, alcance, advertencia legal y versiones |
| [`01-diseno-y-topologia.md`](01-diseno-y-topologia.md) | Arquitectura, direccionamiento, matriz de flujos y Packet Tracer |
| [`02-laboratorio-y-linea-base.md`](02-laboratorio-y-linea-base.md) | Montaje del laboratorio y medición de la línea base |
| [`03-pfsense-y-endurecimiento.md`](03-pfsense-y-endurecimiento.md) | pfSense, SSH, UFW, sysctl, Apache y auditoría |
| [`04-suricata-zabbix-clamav.md`](04-suricata-zabbix-clamav.md) | Detección, monitoreo y antimalware |
| [`05-respaldos-y-fail2ban.md`](05-respaldos-y-fail2ban.md) | restic, Fail2ban y Wazuh opcional |
| [`06-pruebas-y-resultados.md`](06-pruebas-y-resultados.md) | T01-T10, A01-A10, indicadores y registro de resultados |
| [`registro-de-cambios.md`](registro-de-cambios.md) | Plantilla para documentar los ajustes del laboratorio |
| [`07-niveles-basico-e-intermedio.md`](07-niveles-basico-e-intermedio.md) | Adopción por niveles y costos |
| [`08-checklist-cis-ig1.md`](08-checklist-cis-ig1.md) | Controles CIS IG1 y evidencias |
| [`09-solucion-de-problemas.md`](09-solucion-de-problemas.md) | Problemas frecuentes y soluciones |
| [`10-publicacion-y-mantenimiento.md`](10-publicacion-y-mantenimiento.md) | Publicación en GitHub, versionado y mantenimiento |

## Convenciones

- Los comandos se ejecutan como `labadmin` salvo que se indique `sudo`.
- Las IP de ejemplo son las del laboratorio: LAN `192.168.10.0/24`, SRV `192.168.20.0/24`.
- Las capturas y evidencias se guardan en [`../evidencias/`](../evidencias/).
- Los ejemplos de configuración están en [`../configs/`](../configs/).
