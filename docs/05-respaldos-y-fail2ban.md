# 05. Respaldos cifrados, Fail2ban y Wazuh

## Parte A: restic

restic cifra los datos por defecto: sin la clave, el respaldo no se puede leer. En el laboratorio se simula un disco externo con un segundo disco virtual de 20 GB en srv1.

### Preparar el disco

```bash
lsblk
sudo mkfs.ext4 -L respaldos /dev/sdb   # verifica el nombre del disco
sudo mkdir -p /mnt/respaldos
echo 'LABEL=respaldos /mnt/respaldos ext4 defaults,nofail 0 2' | sudo tee -a /etc/fstab
sudo mount -a
df -h /mnt/respaldos
```

### Crear repositorio y primer respaldo

```bash
sudo apt install -y restic
sudo install -d -m 700 /root/.restic
sudo sh -c 'umask 077; read -r -s -p "Clave del repositorio: " K; echo; echo "$K" > /root/.restic/clave'
sudo restic -r /mnt/respaldos/repo --password-file /root/.restic/clave init
sudo restic -r /mnt/respaldos/repo --password-file /root/.restic/clave backup /etc /var/www /home
sudo restic -r /mnt/respaldos/repo --password-file /root/.restic/clave snapshots
sudo restic -r /mnt/respaldos/repo --password-file /root/.restic/clave check
```

### Automatizar

Copia [`../configs/restic/respaldo.env.example`](../configs/restic/respaldo.env.example) a `/etc/respaldo-restic.env` y ajusta los valores. Luego:

```bash
sudo install -m 700 scripts/respaldo-restic.sh /usr/local/bin/respaldo-restic.sh
sudo crontab -e
# 30 1 * * * /usr/local/bin/respaldo-restic.sh >> /var/log/respaldo.log 2>&1
```

### Probar la restauración

```bash
sudo mkdir -p /tmp/prueba-restauracion
time sudo restic -r /mnt/respaldos/repo --password-file /root/.restic/clave \
  restore latest --target /tmp/prueba-restauracion
diff -r /var/www /tmp/prueba-restauracion/var/www && echo "restauración correcta"
```

### Regla 3-2-1

Tres copias, en dos medios distintos y una fuera del lugar. En el laboratorio, copia el repositorio a un disco externo con `scp` o una carpeta compartida de VirtualBox.

### Cifrar archivos sensibles con GnuPG

```bash
gpg --symmetric --cipher-algo AES256 informe.pdf
```

En Windows puedes usar Kleopatra (Gpg4win).

## Parte B: Fail2ban

```bash
sudo apt install -y fail2ban
sudo tee /etc/fail2ban/jail.local > /dev/null <<'EOF'
[DEFAULT]
bantime = 10m
findtime = 10m
maxretry = 4
ignoreip = 127.0.0.1/8 192.168.20.11

[sshd]
enabled = true
mode = aggressive
backend = systemd
EOF
sudo systemctl enable --now fail2ban
sudo fail2ban-client status sshd
```

Prueba desde cli1 con un usuario inexistente:

```bash
for i in 1 2 3 4 5 6; do
  ssh -o PubkeyAuthentication=no -o PreferredAuthentications=password usuario_falso@192.168.20.10
done
```

En srv1:

```bash
sudo fail2ban-client status sshd
sudo fail2ban-client set sshd unbanip 192.168.10.20
```

## Parte C: Wazuh (opcional)

Wazuh requiere 8 GB de RAM y 4 CPU para la instalación todo en uno. Solo es viable con 32 GB de RAM en el equipo anfitrión.

```bash
curl -sO https://packages.wazuh.com/4.14/wazuh-install.sh
sudo bash ./wazuh-install.sh -a
sudo tar -O -xvf wazuh-install-files.tar wazuh-install-files/wazuh-passwords.txt
```

Abre `https://192.168.20.12` desde cli1 y despliega el agente en srv1. Si el hardware no alcanza, Fail2ban cubre la función de bloqueo de accesos.
