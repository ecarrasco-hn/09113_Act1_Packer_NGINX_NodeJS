#!/bin/bash

set -e

APP_DIR="/opt/actividad1"
APP_USER="actividad1"

echo "=========================================="
echo " Configuracion de aplicacion Node.js"
echo "=========================================="

echo "Creando usuario de sistema..."
if ! id "$APP_USER" >/dev/null 2>&1; then
    sudo useradd --system \
        --home-dir "$APP_DIR" \
        --shell /usr/sbin/nologin \
        "$APP_USER"
fi

echo "Preparando directorio de aplicacion..."
sudo mkdir -p "$APP_DIR"
sudo cp -a /tmp/actividad1/. "$APP_DIR/"

echo "Configurando permisos..."
sudo chown -R root:root "$APP_DIR"
sudo chmod -R a+rX "$APP_DIR"

echo "Creando servicio systemd..."
sudo tee /etc/systemd/system/actividad1.service > /dev/null <<'EOF'
[Unit]
Description=Aplicacion web UNIR - Actividad 1
After=network.target

[Service]
Type=simple
User=actividad1
Group=nogroup
WorkingDirectory=/opt/actividad1
Environment=PORT=3000
ExecStart=/usr/bin/node /opt/actividad1/server.js
Restart=on-failure
RestartSec=5
NoNewPrivileges=true
PrivateTmp=true
ProtectHome=true

[Install]
WantedBy=multi-user.target
EOF

echo "Recargando configuracion de systemd..."
sudo systemctl daemon-reload

echo "Habilitando servicio..."
sudo systemctl enable actividad1

echo "Iniciando aplicacion..."
sudo systemctl start actividad1

echo "Verificando estado..."
sudo systemctl is-active actividad1

echo "=========================================="
echo " Configuracion Node.js completada"
echo "=========================================="
