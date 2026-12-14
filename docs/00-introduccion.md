# 00. Introducción

## Propósito

Esta guía permite construir, probar y documentar un modelo de seguridad basado en software libre para organizaciones con recursos limitados. Está pensada para pymes, colegios, ONG y municipios pequeños que no tienen área de TI propia ni presupuesto para licencias comerciales.

El modelo cubre las capas esenciales:

- Firewall perimetral y segmentación con pfSense.
- Servidores Ubuntu Server endurecidos.
- Detección de intrusiones con Suricata.
- Monitoreo y alertas con Zabbix.
- Antimalware con ClamAV.
- Respaldos cifrados con restic.
- Bloqueo de intentos de acceso con Fail2ban.
- Auditoría con Nmap y Lynis.

## A quién está dirigida

A personas con conocimientos básicos de Linux, redes y virtualización que necesiten implementar una protección proporcional en una organización pequeña. No reemplaza la asesoría de un especialista en producción, pero sí entrega una base documentada y replicable.

## Alcance

Incluye:

- Diseño de arquitectura y topología.
- Montaje de un laboratorio virtual.
- Configuración de firewall, servidores, IDS, monitoreo, antimalware y respaldos.
- Plan de pruebas y checklist de controles.
- Guía de publicación y mantenimiento.

No incluye:

- Despliegue en una organización real.
- Certificación ISO 27001 ni cumplimiento legal formal.
- Centro de operaciones de seguridad 24/7.
- Seguridad física.
- Capacitación masiva de usuarios.
- Soporte y mantención indefinida.

## Advertencia legal

Todas las pruebas de seguridad deben realizarse **solo en un laboratorio propio y aislado**, o con **autorización escrita**. Escanear o atacar sistemas ajenos es delito conforme a la Ley 21.459. Kali nunca debe usar adaptador puente hacia la red de la casa o de la institución.

No subas al repositorio contraseñas, claves, configuraciones de pfSense, datos personales ni capturas con información sensible.

## Versiones de referencia

| Herramienta | Versión |
|---|---|
| VirtualBox | 7.x |
| pfSense CE | 2.8.x |
| Ubuntu Server | 24.04 LTS |
| Zabbix | 7.0 LTS |
| Suricata | 8.0.x o paquete de Ubuntu |
| Wazuh (opcional) | 4.14 |
| Kali, Nmap, Lynis, restic, Fail2ban, ClamAV | Estable vigente |

Antes de instalar, confirma en la página oficial que la versión sigue vigente. Si cambia, ajusta el número en la URL o en el nombre del paquete.

## Cómo usar esta guía

1. Lee [`01-diseno-y-topologia.md`](01-diseno-y-topologia.md).
2. Monta el laboratorio con [`02-laboratorio-y-linea-base.md`](02-laboratorio-y-linea-base.md).
3. Configura pfSense y endurece los servidores con [`03-pfsense-y-endurecimiento.md`](03-pfsense-y-endurecimiento.md).
4. Implementa detección, monitoreo y antimalware con [`04-suricata-zabbix-clamav.md`](04-suricata-zabbix-clamav.md).
5. Configura respaldos y bloqueo de accesos con [`05-respaldos-y-fail2ban.md`](05-respaldos-y-fail2ban.md).
6. Ejecuta las pruebas de [`06-pruebas-y-resultados.md`](06-pruebas-y-resultados.md).
7. Revisa el checklist de [`08-checklist-cis-ig1.md`](08-checklist-cis-ig1.md).

## Uso de inteligencia artificial

La documentación se apoyó en asistentes de IA generativa para organizar ideas y revisar redacción. Las fuentes se verificaron, las decisiones técnicas se validaron con documentación oficial y los resultados deben revisarse de forma crítica.
