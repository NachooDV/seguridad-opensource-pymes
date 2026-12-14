# 08. Checklist CIS Controls IG1

El checklist se basa en los CIS Controls v8, grupo de implementación 1. Marca cada control cuando esté implementado y agrega la evidencia correspondiente.

| Control | Cómo lo cubre el modelo | Evidencia | Estado |
|---|---|---|---|
| Inventario de equipos y software | Tabla de direccionamiento y lista de paquetes | Documento y `dpkg -l` | [ ] |
| Protección de datos | Respaldos cifrados con restic y GnuPG | `restic snapshots`, archivos cifrados | [ ] |
| Configuración segura | Endurecimiento de Ubuntu, reglas de pfSense y Lynis | `lynis-report.dat`, reglas exportadas | [ ] |
| Gestión de cuentas y acceso | Llave SSH, `AllowUsers` y política de contraseñas | `sshd_config`, `login.defs` | [ ] |
| Gestión de vulnerabilidades | Actualizaciones automáticas, Nmap y Lynis | Informes de Nmap y Lynis | [ ] |
| Registros de auditoría | auditd, firewall, Suricata y Zabbix | Logs y panel de Zabbix | [ ] |
| Defensa contra malware | ClamAV con escaneo programado | Log de ClamAV y EICAR | [ ] |
| Recuperación de datos | Respaldos periódicos y prueba de restauración | Tiempo de restauración y `diff` | [ ] |
| Gestión de red | pfSense, segmentación LAN/SRV y UFW | Reglas y `ufw status` | [ ] |
| Concientización y respuesta | Recomendaciones en el README y guía breve | Documento de buenas prácticas | [ ] |

## Cómo usar el checklist

1. Copia este archivo a `docs/registro-cis-ig1.md` si quieres conservar tu propio registro.
2. Marca `[x]` cuando el control esté implementado y verificado.
3. Agrega la ruta de la evidencia en la columna correspondiente.
4. Revisa el checklist al cierre de cada fase.

## Nota

El checklist no reemplaza una auditoría formal ni una certificación ISO 27001. Es una herramienta de priorización y documentación para organizaciones pequeñas.
