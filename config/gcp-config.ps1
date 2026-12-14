
# ============================================================
# UNIR - Actividad 1 - Herramientas DevOps
# Configuracion general para Google Cloud Platform
# ============================================================

$ErrorActionPreference = "Stop"

# ------------------------------------------------------------
# Proyecto y ubicacion de Google Cloud
# ------------------------------------------------------------

$GCP_PROJECT_ID = "unir-09113-actividad1-gcp"
$GCP_REGION = "us-central1"
$GCP_ZONE = "us-central1-a"

# ------------------------------------------------------------
# Imagen base
# ------------------------------------------------------------

$GCP_SOURCE_IMAGE_FAMILY = "ubuntu-2404-lts-amd64"
$GCP_SOURCE_IMAGE_PROJECT = "ubuntu-os-cloud"

# ------------------------------------------------------------
# Configuracion de maquinas virtuales
# ------------------------------------------------------------

# Maquina temporal utilizada por Packer
$GCP_BUILDER_MACHINE_TYPE = "e2-small"

# Maquina definitiva de la actividad
$GCP_FINAL_MACHINE_TYPE = "e2-micro"

# Disco de la imagen generada
$GCP_DISK_SIZE_GB = 20
$GCP_DISK_TYPE = "pd-standard"

# ------------------------------------------------------------
# Red
# ------------------------------------------------------------

$GCP_NETWORK = "default"

# ------------------------------------------------------------
# Nombres de recursos
# ------------------------------------------------------------

$GCP_IMAGE_NAME_PREFIX = "actividad1-nginx-nodejs"
$GCP_INSTANCE_NAME = "actividad1-gcp"

# ------------------------------------------------------------
# Variables de entorno para Packer
# ------------------------------------------------------------

$env:GCP_PROJECT_ID = $GCP_PROJECT_ID
$env:GCP_REGION = $GCP_REGION
$env:GCP_ZONE = $GCP_ZONE
$env:GCP_SOURCE_IMAGE_FAMILY = $GCP_SOURCE_IMAGE_FAMILY
$env:GCP_SOURCE_IMAGE_PROJECT = $GCP_SOURCE_IMAGE_PROJECT
$env:GCP_BUILDER_MACHINE_TYPE = $GCP_BUILDER_MACHINE_TYPE
$env:GCP_FINAL_MACHINE_TYPE = $GCP_FINAL_MACHINE_TYPE
$env:GCP_DISK_SIZE_GB = "$GCP_DISK_SIZE_GB"
$env:GCP_DISK_TYPE = $GCP_DISK_TYPE
$env:GCP_NETWORK = $GCP_NETWORK
$env:GCP_IMAGE_NAME_PREFIX = $GCP_IMAGE_NAME_PREFIX
$env:GCP_INSTANCE_NAME = $GCP_INSTANCE_NAME

# ------------------------------------------------------------
# Resumen de configuracion
# ------------------------------------------------------------

Write-Host ""
Write-Host "=============================================="
Write-Host " CONFIGURACION GOOGLE CLOUD - ACTIVIDAD 1"
Write-Host "=============================================="
Write-Host "Proyecto             : $GCP_PROJECT_ID"
Write-Host "Region               : $GCP_REGION"
Write-Host "Zona                 : $GCP_ZONE"
Write-Host "Imagen base          : $GCP_SOURCE_IMAGE_FAMILY"
Write-Host "Proyecto imagen base : $GCP_SOURCE_IMAGE_PROJECT"
Write-Host "Maquina Packer       : $GCP_BUILDER_MACHINE_TYPE"
Write-Host "Maquina definitiva  : $GCP_FINAL_MACHINE_TYPE"
Write-Host "Disco                : $GCP_DISK_SIZE_GB GB"
Write-Host "Red                  : $GCP_NETWORK"
Write-Host "=============================================="
Write-Host "Variables de entorno configuradas."
Write-Host ""
