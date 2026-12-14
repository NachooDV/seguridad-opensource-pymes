# Seguridad open source para organizaciones con recursos limitados

Guía práctica y scripts para fortalecer la infraestructura de seguridad de pymes, colegios, ONG y municipios pequeños usando Linux y software libre.

> **Proyecto de Especialidad** — Ingeniería en Ciberseguridad, AIEP.  
> **Autor:** Ignacio de la Vega Quintana.  
> **Versión:** 0.1.0 (guía base y estructura del repositorio; los resultados de laboratorio se completan en `docs/06-pruebas-y-resultados.md`).

## Problema

Las organizaciones pequeñas dependen de sus sistemas informáticos, pero rara vez cuentan con presupuesto, personal especializado o herramientas adecuadas para protegerse. Cerca del 70% de las pymes chilenas no dispone de medidas de ciberseguridad suficientes y los ataques aumentaron un 30% durante el primer semestre de 2024. A ello se suman el desconocimiento normativo y la entrada en vigencia de la Ley 21.719 de Protección de Datos Personales.

Este repositorio propone un modelo proporcional al tamaño y al riesgo de una organización pequeña: proteger el perímetro, segmentar la red, endurecer los servidores, detectar intrusiones, monitorear servicios, controlar malware y respaldar la información de forma cifrada, sin costos de licenciamiento.

## Qué incluye

- Arquitectura de referencia con pfSense, Ubuntu Server, Suricata, Zabbix, ClamAV, restic y Fail2ban.
- Guía de implementación en ocho fases, con comandos y verificaciones.
- Scripts de apoyo para endurecimiento, respaldos, línea base y auditoría.
- Configuraciones de ejemplo sanitizadas (sin contraseñas ni claves).
- Plan de pruebas T01-T10 y ataques simulados A01-A10.
- Checklist de controles CIS Controls v8, grupo de implementación 1.
- Evidencias de diseño: topología en Packet Tracer y ACL del router FW-SIM.

## Arquitectura

![Topología del laboratorio](evidencias/topologia-packet-tracer.png)

| Zona | Red | Equipos | Direcciones |
|---|---|---|---|
| WAN | 10.0.2.0/24 (NAT) | pfSense `em0`, Kali `eth0` | DHCP |
| LAN | 192.168.10.0/24 | pfSense `.1`, cli1 `.20`, Kali `.30` | Estáticas / DHCP |
| SRV | 192.168.20.0/24 | pfSense `.1`, srv1 `.10`, mon `.11`, Wazuh `.12` | Estáticas |

La matriz de flujos, el direccionamiento completo y las reglas de pfSense están en [`docs/01-diseno-y-topologia.md`](docs/01-diseno-y-topologia.md).

## Niveles de servicio

| Nivel | Para quién | Qué incluye |
|---|---|---|
| Básico | Organizaciones muy pequeñas o con poco presupuesto | pfSense con reglas básicas, servidores endurecidos, Lynis, ClamAV, respaldos cifrados y checklist mínimo |
| Intermedio | Organizaciones de 10 a 30 equipos que manejan más datos personales | Todo lo básico, más Suricata, Zabbix, Fail2ban, Wazuh opcional, segmentación, VPN y pruebas periódicas |

## Requisitos

- Equipo anfitrión con virtualización activada, 4 núcleos, 16 GB de RAM y 150 GB de disco libre.
- VirtualBox 7.x (o Proxmox VE como alternativa).
- pfSense CE 2.8.x, Ubuntu Server 24.04 LTS, Zabbix 7.0 LTS, Suricata 8.0.x, Wazuh 4.14 opcional.
- Kali Linux, Nmap, Lynis, restic, Fail2ban y ClamAV en su versión estable.
- Conocimientos básicos de Linux, redes y virtualización.

## Inicio rápido

1. **Clona el repositorio** y lee [`docs/00-introduccion.md`](docs/00-introduccion.md).
2. **Revisa el diseño** en [`docs/01-diseno-y-topologia.md`](docs/01-diseno-y-topologia.md).
3. **Monta el laboratorio** siguiendo [`docs/02-laboratorio-y-linea-base.md`](docs/02-laboratorio-y-linea-base.md).
4. **Endurece los servidores** con [`scripts/endurecer-ubuntu.sh`](scripts/endurecer-ubuntu.sh) o paso a paso en [`docs/03-pfsense-y-endurecimiento.md`](docs/03-pfsense-y-endurecimiento.md).
5. **Implementa detección, monitoreo y respaldos** en [`docs/04-suricata-zabbix-clamav.md`](docs/04-suricata-zabbix-clamav.md) y [`docs/05-respaldos-y-fail2ban.md`](docs/05-respaldos-y-fail2ban.md).
6. **Ejecuta las pruebas** de [`docs/06-pruebas-y-resultados.md`](docs/06-pruebas-y-resultados.md) y registra las evidencias en `evidencias/`.

## Estructura del repositorio

```text
seguridad-opensource-pymes/
├── README.md
├── LICENSE
├── LICENSE-docs
├── CHANGELOG.md
├── CONTRIBUTING.md
├── SECURITY.md
├── CITATION.cff
├── .gitignore
├── .gitattributes
├── docs/
│   ├── 00-introduccion.md
│   ├── 01-diseno-y-topologia.md
│   ├── 02-laboratorio-y-linea-base.md
│   ├── 03-pfsense-y-endurecimiento.md
│   ├── 04-suricata-zabbix-clamav.md
│   ├── 05-respaldos-y-fail2ban.md
│   ├── 06-pruebas-y-resultados.md
│   ├── registro-de-cambios.md
│   ├── 07-niveles-basico-e-intermedio.md
│   ├── 08-checklist-cis-ig1.md
│   ├── 09-solucion-de-problemas.md
│   └── 10-publicacion-y-mantenimiento.md
├── scripts/
│   ├── endurecer-ubuntu.sh
│   ├── respaldo-restic.sh
│   ├── verificar-lynis.sh
│   └── linea-base-nmap.sh
├── configs/
│   ├── ssh/99-hardening.conf
│   ├── sysctl/99-hardening.conf
│   ├── fail2ban/jail.local
│   ├── apache/security.conf
│   ├── zabbix/nginx-8080.conf
│   ├── restic/respaldo.env.example
│   ├── restic/respaldo.cron
│   ├── ufw/README.md
│   ├── pfsense/README.md
│   └── suricata/README.md
└── evidencias/
    ├── README.md
    ├── topologia-packet-tracer.png
    └── acl-fw-sim.png
```

## Documentación

| Documento | Contenido |
|---|---|
| [`docs/00-introduccion.md`](docs/00-introduccion.md) | Propósito, alcance y advertencia legal |
| [`docs/01-diseno-y-topologia.md`](docs/01-diseno-y-topologia.md) | Arquitectura, direccionamiento y matriz de flujos |
| [`docs/02-laboratorio-y-linea-base.md`](docs/02-laboratorio-y-linea-base.md) | Montaje del laboratorio y línea base |
| [`docs/03-pfsense-y-endurecimiento.md`](docs/03-pfsense-y-endurecimiento.md) | pfSense, SSH, UFW, sysctl y Apache |
| [`docs/04-suricata-zabbix-clamav.md`](docs/04-suricata-zabbix-clamav.md) | Detección, monitoreo y antimalware |
| [`docs/05-respaldos-y-fail2ban.md`](docs/05-respaldos-y-fail2ban.md) | restic, Fail2ban y Wazuh opcional |
| [`docs/06-pruebas-y-resultados.md`](docs/06-pruebas-y-resultados.md) | T01-T10, A01-A10 e indicadores |
| [`docs/registro-de-cambios.md`](docs/registro-de-cambios.md) | Plantilla de registro de ajustes |
| [`docs/07-niveles-basico-e-intermedio.md`](docs/07-niveles-basico-e-intermedio.md) | Adopción por niveles y costos |
| [`docs/08-checklist-cis-ig1.md`](docs/08-checklist-cis-ig1.md) | Controles CIS IG1 y evidencias |
| [`docs/09-solucion-de-problemas.md`](docs/09-solucion-de-problemas.md) | Problemas frecuentes y soluciones |
| [`docs/10-publicacion-y-mantenimiento.md`](docs/10-publicacion-y-mantenimiento.md) | Publicación, versionado y mantenimiento |

## Scripts

| Script | Uso |
|---|---|
| [`scripts/endurecer-ubuntu.sh`](scripts/endurecer-ubuntu.sh) | Endurecimiento base de Ubuntu Server (SSH, UFW, sysctl, Apache, auditoría) |
| [`scripts/respaldo-restic.sh`](scripts/respaldo-restic.sh) | Respaldo cifrado, retención y verificación con restic |
| [`scripts/verificar-lynis.sh`](scripts/verificar-lynis.sh) | Auditoría con Lynis y extracción del hardening index |
| [`scripts/linea-base-nmap.sh`](scripts/linea-base-nmap.sh) | Escaneos de línea base con Nmap |

Todos los scripts deben revisarse antes de ejecutarse. Están pensados para un laboratorio aislado y requieren `sudo`.

## Resultados esperados

| Indicador | Meta |
|---|---|
| Hallazgos de la línea base corregidos | ≥ 80% |
| Ataques simulados detectados | ≥ 90% (9 de 10) |
| Mejora del hardening index de Lynis | ≥ +20 puntos |
| Tiempo medio de alerta en Zabbix | < 5 minutos |
| Restauración de respaldo | < 1 hora |
| Controles CIS IG1 aplicables | ≥ 80% |
| Ahorro de licencias | ≥ 50% |

## Advertencia legal

Todas las pruebas de seguridad deben realizarse **únicamente en un laboratorio propio y aislado**, o con **autorización escrita** de la organización. Escanear o atacar sistemas ajenos es delito conforme a la Ley 21.459. Kali nunca debe usar adaptador puente hacia la red de la casa o de la institución. No subas contraseñas, claves, configuraciones de pfSense ni datos personales al repositorio.

## Licencia

- Código y scripts: **MIT** (ver [`LICENSE`](LICENSE)).
- Documentación y textos de la guía: **CC BY 4.0** (ver [`LICENSE-docs`](LICENSE-docs)).

## Contacto

Ignacio de la Vega Quintana — `IGNACIO.DELAVEGA@CORREOAIEP.CL`

## Agradecimientos

A la comunidad open source de pfSense, Ubuntu, Suricata, Zabbix, ClamAV, restic, Fail2ban, Lynis, Nmap y Kali Linux, cuya documentación y herramientas hacen posible este proyecto.
