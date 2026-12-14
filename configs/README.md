# Configuraciones de ejemplo

Esta carpeta contiene configuraciones **sanitizadas**, pensadas como referencia para el laboratorio. No incluyen contraseñas, claves, certificados ni direcciones reales de una organización.

| Carpeta | Contenido |
|---|---|
| `ssh/` | Fragmento de endurecimiento de OpenSSH |
| `sysctl/` | Parámetros del kernel orientados a seguridad |
| `fail2ban/` | Configuración base de bloqueo de intentos SSH |
| `apache/` | Endurecimiento de Apache |
| `zabbix/` | Fragmento de nginx para el panel en el puerto 8080 |
| `restic/` | Ejemplo de variables de entorno y cron para respaldos |
| `ufw/` | Reglas de cortafuegos por rol |
| `pfsense/` | Alias y reglas de referencia (sin XML con secretos) |
| `suricata/` | Categorías y configuración de referencia |

## Importante

- No subas a GitHub el respaldo XML de pfSense: contiene contraseñas, claves y certificados.
- No subas archivos `.env`, `*.key`, `*.pem`, `id_*` ni configuraciones reales.
- Ajusta las direcciones IP, usuarios y rutas a tu entorno antes de usar estos ejemplos.
