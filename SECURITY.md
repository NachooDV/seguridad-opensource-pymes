# Política de seguridad

## Alcance

Este repositorio contiene documentación, scripts y configuraciones de ejemplo para un laboratorio de seguridad. No es un producto listo para producción y no incluye soporte 24/7.

## Reporte de vulnerabilidades

Si encuentras un problema de seguridad en los scripts o en la guía:

1. No lo publiques en un issue público.
2. Envía un correo a `IGNACIO.DELAVEGA@CORREOAIEP.CL` con:
   - Descripción del problema.
   - Pasos para reproducirlo.
   - Impacto estimado.
   - Versión de Ubuntu, pfSense o herramienta afectada.
3. Espera una respuesta antes de divulgar el problema.

## Reglas de uso

- Todas las pruebas deben realizarse en un laboratorio propio y aislado, o con autorización escrita.
- No escanees ni ataques sistemas de terceros.
- No subas secretos, claves, contraseñas, configuraciones de pfSense ni datos personales al repositorio.
- Revisa cada script antes de ejecutarlo y adapta las direcciones IP, usuarios y rutas a tu entorno.

## Versiones soportadas

La guía se mantiene para Ubuntu Server 24.04 LTS, pfSense CE 2.8.x, Zabbix 7.0 LTS, Suricata 8.0.x y las versiones estables vigentes de Kali Linux, Nmap, Lynis, restic, Fail2ban y ClamAV. Las versiones nuevas pueden requerir ajustes.
