# ============================================================
# UNIR - Actividad 1
# Configuracion de Azure
# Herramientas DevOps - 09113
# ============================================================

$ErrorActionPreference = "Stop"

Write-Host "`nValidando sesion de Azure CLI..." -ForegroundColor Cyan

# ------------------------------------------------------------
# 1. Validar Azure CLI y sesion activa
# ------------------------------------------------------------

if (-not (Get-Command az -ErrorAction SilentlyContinue)) {
    throw "Azure CLI no esta instalada o no esta disponible en PATH."
}

$accountJson = az account show --output json

if ($LASTEXITCODE -ne 0) {
    throw "No existe una sesion activa de Azure CLI. Ejecuta az login."
}

$account = $accountJson | ConvertFrom-Json

if ($account.state -ne "Enabled") {
    throw "La suscripcion activa no esta habilitada."
}

$env:AZURE_SUBSCRIPTION_ID = $account.id
$env:AZURE_TENANT_ID = $account.tenantId

Write-Host "Suscripcion: $($account.name)" -ForegroundColor Green
Write-Host "Subscription ID: $env:AZURE_SUBSCRIPTION_ID"
Write-Host "Tenant ID: $env:AZURE_TENANT_ID"

# ------------------------------------------------------------
# 2. Configuracion regional
# ------------------------------------------------------------

$env:AZURE_LOCATION = "eastus2"

# ------------------------------------------------------------
# 3. Grupos de recursos
# ------------------------------------------------------------

# Packer creara este grupo temporal y lo eliminara al finalizar
$env:AZURE_TEMP_RESOURCE_GROUP = "rg-09113-packer-build"

# Este grupo debe existir antes de guardar la imagen
$env:AZURE_IMAGE_RESOURCE_GROUP = "rg-09113-packer-images"

# ------------------------------------------------------------
# 4. Configuracion de la VM de construccion
# ------------------------------------------------------------

$env:AZURE_BUILD_VM_SIZE = "Standard_D2_v3"
$env:AZURE_SSH_USERNAME = "azureuser"

# ------------------------------------------------------------
# 5. Imagen Ubuntu Marketplace
# ------------------------------------------------------------

$env:AZURE_IMAGE_PUBLISHER = "Canonical"
$env:AZURE_IMAGE_OFFER = "ubuntu-24_04-lts"
$env:AZURE_IMAGE_SKU = "server"
$env:AZURE_IMAGE_VERSION = "24.04.202612110"

# ------------------------------------------------------------
# 6. Imagen personalizada resultante
# ------------------------------------------------------------

$env:AZURE_IMAGE_NAME = "img-09113-ubuntu2404-nginx-nodejs"

# ------------------------------------------------------------
# 7. Resumen de configuracion
# ------------------------------------------------------------

Write-Host "`n============================================"
Write-Host " CONFIGURACION AZURE - ACTIVIDAD 1"
Write-Host "============================================"
Write-Host "Region: $env:AZURE_LOCATION"
Write-Host "VM de construccion: $env:AZURE_BUILD_VM_SIZE"
Write-Host "Imagen base: $env:AZURE_IMAGE_PUBLISHER`:$env:AZURE_IMAGE_OFFER`:$env:AZURE_IMAGE_SKU"
Write-Host "Version: $env:AZURE_IMAGE_VERSION"
Write-Host "Resource Group temporal: $env:AZURE_TEMP_RESOURCE_GROUP"
Write-Host "Resource Group de imagen: $env:AZURE_IMAGE_RESOURCE_GROUP"
Write-Host "Imagen resultante: $env:AZURE_IMAGE_NAME"
Write-Host "============================================"

Write-Host "`nConfiguracion cargada correctamente." -ForegroundColor Green