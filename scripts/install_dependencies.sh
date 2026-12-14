#!/bin/bash

set -e

echo "=========================================="
echo " Instalacion de dependencias"
echo "=========================================="

echo "Actualizando repositorios..."
sudo apt-get update

echo "Instalando Node.js y Nginx..."
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y nginx nodejs

echo "Verificando versiones instaladas..."
node --version
nginx -v

echo "=========================================="
echo " Instalacion completada"
echo "=========================================="
