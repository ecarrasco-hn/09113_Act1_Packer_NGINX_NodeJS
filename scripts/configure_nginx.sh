#!/bin/bash

set -e

echo "=========================================="
echo " Configuracion de Nginx"
echo "=========================================="

echo "Creando configuracion del sitio..."

sudo tee /etc/nginx/sites-available/actividad1 > /dev/null <<'EOF'
server {
    listen 80 default_server;
    listen [::]:80 default_server;

    server_name _;

    location / {
        proxy_pass http://127.0.0.1:3000;
        proxy_http_version 1.1;

        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
EOF

echo "Deshabilitando sitio predeterminado..."
sudo rm -f /etc/nginx/sites-enabled/default

echo "Habilitando sitio actividad1..."
sudo ln -sfn /etc/nginx/sites-available/actividad1 \
    /etc/nginx/sites-enabled/actividad1

echo "Validando configuracion de Nginx..."
sudo nginx -t

echo "Habilitando servicio Nginx..."
sudo systemctl enable nginx

echo "Reiniciando Nginx..."
sudo systemctl restart nginx

echo "Verificando estado del servicio..."
sudo systemctl is-active nginx

echo "Probando endpoint de salud..."
curl --fail http://127.0.0.1/health

echo ""
echo "=========================================="
echo " Configuracion Nginx completada"
echo "=========================================="