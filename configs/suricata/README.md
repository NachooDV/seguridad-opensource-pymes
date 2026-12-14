# Suricata: configuración de referencia

## Plan A: paquete de pfSense

1. `System > Package Manager > Available Packages` → instalar `suricata`.
2. `Services > Suricata > Global Settings`:
   - Instalar reglas ET Open.
   - Actualización cada 12 horas.
   - Activar `Live Rule Swap on Update`.
3. `Updates` → actualizar reglas.
4. `Interfaces` → agregar LAN y WAN:
   - `Enable`.
   - `Send Alerts to System Log`.
   - `Block Offenders` desactivado (modo IDS).
   - Perfil `Medium`.
5. `Categories` → activar solo las necesarias:
   - `emerging-scan`
   - `emerging-exploit`
   - `emerging-malware`
   - `emerging-web_server`
   - `emerging-attack_response`

## Plan B: Suricata en Ubuntu

```yaml
# /etc/suricata/suricata.yaml (fragmento)
vars:
  address-groups:
    HOME_NET: "[192.168.20.0/24]"

af-packet:
  - interface: enp0s3
```

```bash
sudo add-apt-repository -y ppa:oisf/suricata-stable
sudo apt update
sudo apt install -y suricata
sudo suricata-update
sudo systemctl enable --now suricata
sudo tail -f /var/log/suricata/fast.log
```

## Prueba

```bash
# Desde Kali, con el adaptador LAN activo
sudo nmap -sS -sV -A -p 1-1000 192.168.20.10
curl http://testmynids.org/uid/index.html
```

Revisa las alertas en `Services > Suricata > Alerts` o en `fast.log`. Un escaneo SYN simple puede no generar alerta; los escaneos con `-sV` o `-A` suelen disparar reglas.
