# 09. Solución de problemas frecuentes

| Síntoma | Causa probable | Qué hacer |
|---|---|---|
| La VM no arranca o dice que no hay virtualización | VT-x o AMD-V desactivado, o conflicto con Hyper-V | Activa la virtualización en la BIOS; desactiva Hyper-V si es necesario |
| pfSense no obtiene IP en la WAN | La red NAT `lab-wan` no tiene DHCP o el adaptador no está en esa red | Revisa la red NAT y el adaptador 1 |
| No hay internet desde pfSense o la LAN | Quedó activa la opción de bloquear redes privadas en la WAN | Desmárcala en `Interfaces > WAN` (solo laboratorio) |
| srv1 no puede ejecutar `apt update` | Falta la regla de salida en SRV o el DNS no responde | Revisa las reglas SRV y el DNS `192.168.20.1` |
| Quedaste fuera por SSH | Error en `sshd_config` o en UFW | Entra por la consola de VirtualBox y corrige; valida con `sshd -t` |
| El panel de Zabbix no carga | nginx o php-fpm detenidos, o puerto sin abrir | Reinicia servicios y revisa UFW y `listen 8080` |
| Zabbix no ve el agente | UFW o configuración del agente | Revisa `Server`, `Hostname` y la regla del puerto 10050 |
| Suricata no genera alertas | Interfaz detenida, sin reglas o categorías vacías | Revisa la interfaz, las reglas y las categorías |
| La máquina se vuelve muy lenta | Falta de memoria por tener todas las VM encendidas | Apaga lo que no uses; no instales `clamav-daemon` |
| restic dice “wrong password” | Clave distinta a la del archivo | Verifica `/root/.restic/clave` y la clave del gestor |
| Fail2ban bloqueó a cli1 | Es el comportamiento esperado en la prueba | Desbloquea con `fail2ban-client set sshd unbanip 192.168.10.20` |
| Lynis no está instalado | No se agregó el repositorio o el clon | Instala con `apt install lynis` o clona `https://github.com/CISOfy/lynis` |

## Consejos generales

- Toma una instantánea antes de cada cambio grande.
- Revisa los logs de pfSense (`Status > System Logs > Firewall`) cuando algo no conecte.
- No desactives UFW sin tener otra vía de acceso a la VM.
- Documenta el cambio y vuelve a medir con Nmap y Lynis.
