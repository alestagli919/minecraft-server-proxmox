#!/usr/bin/env bash
# Instala un servidor de Minecraft Java vanilla (última versión) como servicio
set -euo pipefail

DIR=/opt/minecraft
RAM="${RAM:-3G}"

[ "$(id -u)" -eq 0 ] || { echo "Ejecuta con sudo" >&2; exit 1; }

echo "== Instalando dependencias =="
apt-get update -q
apt-get install -y -q openjdk-21-jre-headless curl jq screen

echo "== Creando usuario y carpeta =="
id minecraft &>/dev/null || useradd -r -m -d "$DIR" -s /bin/bash minecraft
mkdir -p "$DIR"

echo "== Descargando la última versión del servidor =="
MANIFEST=https://piston-meta.mojang.com/mc/game/version_manifest_v2.json
VERSION=$(curl -s "$MANIFEST" | jq -r '.latest.release')
VERSION_URL=$(curl -s "$MANIFEST" | jq -r --arg v "$VERSION" '.versions[] | select(.id==$v) | .url')
JAR_URL=$(curl -s "$VERSION_URL" | jq -r '.downloads.server.url')
curl -s -o "$DIR/server.jar" "$JAR_URL"
echo "Versión instalada: $VERSION"

echo "eula=true" > "$DIR/eula.txt"
cp "$(dirname "$0")/server.properties" "$DIR/server.properties"
chown -R minecraft:minecraft "$DIR"

echo "== Creando servicio =="
sed "s/-Xmx3G/-Xmx$RAM/" "$(dirname "$0")/minecraft.service" > /etc/systemd/system/minecraft.service
systemctl daemon-reload
systemctl enable --now minecraft

echo "Listo. Servidor escuchando en el puerto 25565."
