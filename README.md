# ⛏️ Servidor de Minecraft en Proxmox

Servidor de Minecraft Java (vanilla) para jugar con mis amigos, montado en un contenedor LXC de Proxmox con Ubuntu 24.04. Se publica a Internet con **playit.gg**, sin abrir puertos en el router.

## Qué incluye

- `install.sh`: instala Java, descarga la última versión del servidor, acepta el EULA y crea el servicio.
- `minecraft.service`: servicio de systemd que arranca el servidor al encender el contenedor y lo reinicia si se cae.
- `server.properties`: configuración usada (distancia de visión de 20 chunks, acceso sin cuenta premium).

## Pasos

### 1. Contenedor en Proxmox
- Plantilla Ubuntu 24.04, 2 núcleos, 4 GB de RAM, 20 GB de disco.
- Red con IP fija en la LAN (p. ej. `192.168.1.60/24`).

### 2. Instalar el servidor
```bash
git clone https://github.com/alestagli919/minecraft-server-proxmox.git
cd minecraft-server-proxmox
sudo bash install.sh
```

### 3. Comprobar
```bash
systemctl status minecraft
journalctl -u minecraft -f     # ver el log en directo
```

### 4. Acceso desde Internet con playit.gg
```bash
curl -SsL https://playit-cloud.github.io/ppa/key.gpg | gpg --dearmor | sudo tee /etc/apt/trusted.gpg.d/playit.gpg >/dev/null
echo "deb [signed-by=/etc/apt/trusted.gpg.d/playit.gpg] https://playit-cloud.github.io/ppa/data ./" | sudo tee /etc/apt/sources.list.d/playit-cloud.list
sudo apt update && sudo apt install playit
playit setup
```
En el panel de playit.gg se crea un túnel **Minecraft Java** hacia `127.0.0.1:25565` y se comparte la dirección que da con los amigos.

## Por qué así

- **LXC en vez de VM**: consume mucha menos RAM y arranca en segundos.
- **systemd**: el servidor se levanta solo tras un reinicio y se para de forma limpia.
- **playit.gg**: no hace falta tocar el router ni exponer la IP pública de casa.
- **Backups**: el contenedor entra en la copia programada de Proxmox (`vzdump`) de mi [homelab](https://github.com/alestagli919/homelab).
