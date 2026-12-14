# ============================================================
# UNIR - Actividad 1 - Herramientas DevOps
# Despliegue de VM definitiva en Google Cloud Platform
# ============================================================

param(
    [string]$ManifestPath = "manifest-gcp.json"
)


$ErrorActionPreference = "Stop"

$Gcloud = (Get-Command gcloud.cmd -ErrorAction Stop).Source

Write-Host ""
Write-Host "=============================================="
Write-Host " DESPLIEGUE GCP - ACTIVIDAD 1"
Write-Host "=============================================="

# ------------------------------------------------------------
# 1. Cargar configuracion GCP
# ------------------------------------------------------------

$ProjectRoot = (Get-Location).Path
$configPath = Join-Path $ProjectRoot "config\gcp-config.ps1"

if (-not (Test-Path $configPath)) {
    throw "No se encontro config/gcp-config.ps1"
}

. $configPath

# ------------------------------------------------------------
# 2. Validar herramientas y autenticacion
# ------------------------------------------------------------

if (-not (Get-Command gcloud -ErrorAction SilentlyContinue)) {
    throw "No se encontro Google Cloud CLI (gcloud)."
}


& $Gcloud auth application-default print-access-token | Out-Null

if ($LASTEXITCODE -ne 0) {
    throw "No se pudo obtener el token de autenticacion ADC."
}


& $Gcloud config set project $env:GCP_PROJECT_ID

if ($LASTEXITCODE -ne 0) {
    throw "No se pudo establecer el proyecto GCP."
}

# ------------------------------------------------------------
# 3. Leer manifiesto de Packer
# ------------------------------------------------------------

$manifestFullPath = Join-Path $ProjectRoot $ManifestPath

if (-not (Test-Path $manifestFullPath)) {
    throw "No se encontro el manifiesto: $manifestFullPath"
}

$manifest = Get-Content $manifestFullPath -Raw | ConvertFrom-Json

$build = $manifest.builds |
Where-Object { $_.builder_type -eq "googlecompute" } |
Sort-Object build_time |
Select-Object -Last 1

if (-not $build) {
    throw "El manifiesto no contiene una imagen de Google Compute."
}

$artifactId = $build.artifact_id
$imageName = ($artifactId -split "/")[-1]

if ([string]::IsNullOrWhiteSpace($imageName)) {
    throw "No se pudo identificar el nombre de la imagen."
}

Write-Host ""
Write-Host "Imagen generada por Packer: $imageName"

# ------------------------------------------------------------
# 4. Verificar que la imagen exista en GCP
# ------------------------------------------------------------

& $Gcloud compute images describe $imageName --project=$env:GCP_PROJECT_ID --format="value(name)" | Out-Null

if ($LASTEXITCODE -ne 0) {
    throw "La imagen $imageName no existe en el proyecto GCP."
}

Write-Host "Imagen verificada correctamente."

# ------------------------------------------------------------
# 5. Crear regla de firewall HTTP si no existe
# ------------------------------------------------------------

$firewallName = "actividad1-allow-http"
$networkTag = "actividad1-http"

$existingFirewall = & $Gcloud compute firewall-rules list --project=$env:GCP_PROJECT_ID --filter="name=$firewallName" --format="value(name)"

if ($LASTEXITCODE -ne 0) {
    throw "No se pudieron consultar las reglas de firewall."
}

if (-not $existingFirewall) {
    Write-Host ""
    Write-Host "Creando regla de firewall HTTP..."

    & $Gcloud compute firewall-rules create $firewallName --project=$env:GCP_PROJECT_ID --direction=INGRESS --priority=1000 --network=$env:GCP_NETWORK --action=ALLOW --rules=tcp:80 --source-ranges=0.0.0.0/0 --target-tags=$networkTag

    if ($LASTEXITCODE -ne 0) {
        throw "No se pudo crear la regla de firewall HTTP."
    }
}
else {
    Write-Host "La regla de firewall HTTP ya existe."
}

# ------------------------------------------------------------
# 6. Generar nombre unico y verificar existencia de VM
# ------------------------------------------------------------

# Obtener timestamp del nombre de la imagen generada por Packer
if ($imageName -notmatch "^actividad1-nginx-nodejs-(\d+)$") {
    throw "El nombre de la imagen no contiene un timestamp valido: $imageName"
}

$buildTimestamp = $Matches[1]

# Generar nombre unico para la instancia
$instanceName = "$($env:GCP_INSTANCE_NAME)-$buildTimestamp"

Write-Host "Timestamp de construccion: $buildTimestamp"
Write-Host "Nombre de instancia: $instanceName"

$existingInstance = & $Gcloud compute instances list --project=$env:GCP_PROJECT_ID --filter="name=$instanceName" --zones=$env:GCP_ZONE --format="value(name)"
if ($LASTEXITCODE -ne 0) {
    throw "No se pudo consultar la existencia de la VM."
}

if ($existingInstance) {
    throw "La VM $instanceName ya existe. No se sobrescribira."
}

# ------------------------------------------------------------
# 7. Crear VM definitiva
# ------------------------------------------------------------

Write-Host ""
Write-Host "Creando maquina virtual definitiva..."
Write-Host "Instancia : $instanceName"
Write-Host "Tipo      : $env:GCP_FINAL_MACHINE_TYPE"
Write-Host "Zona      : $env:GCP_ZONE"

& $Gcloud compute instances create $instanceName --project=$env:GCP_PROJECT_ID --zone=$env:GCP_ZONE --machine-type=$env:GCP_FINAL_MACHINE_TYPE --image=$imageName --image-project=$env:GCP_PROJECT_ID --boot-disk-size="${env:GCP_DISK_SIZE_GB}GB" --boot-disk-type=$env:GCP_DISK_TYPE --network=$env:GCP_NETWORK --tags=$networkTag

if ($LASTEXITCODE -ne 0) {
    throw "No se pudo crear la maquina virtual."
}

# ------------------------------------------------------------
# 8. Obtener IP publica
# ------------------------------------------------------------

Write-Host ""
Write-Host "Obteniendo direccion IP publica..."

$publicIp = & $Gcloud compute instances describe $instanceName --zone=$env:GCP_ZONE --project=$env:GCP_PROJECT_ID --format="get(networkInterfaces[0].accessConfigs[0].natIP)"

if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($publicIp)) {
    throw "No se pudo obtener la IP publica de la VM."
}

Write-Host "IP publica: $publicIp"

# ------------------------------------------------------------
# 9. Validar servicio HTTP
# ------------------------------------------------------------

$healthUrl = "http://${publicIp}/health"
$httpOk = $false

Write-Host ""
Write-Host "Esperando respuesta del servicio web..."

for ($attempt = 1; $attempt -le 18; $attempt++) {

    try {
        $response = Invoke-WebRequest -Uri $healthUrl -UseBasicParsing -TimeoutSec 10

        if ($response.StatusCode -eq 200) {
            $httpOk = $true
            break
        }
    }
    catch {
        Write-Host "Intento $attempt de 18: servicio aun no disponible."
    }

    Start-Sleep -Seconds 10
}

if (-not $httpOk) {
    throw "La VM fue creada, pero el endpoint HTTP no respondio correctamente: $healthUrl"
}

# ------------------------------------------------------------
# 10. Resumen final
# ------------------------------------------------------------

Write-Host ""
Write-Host "=============================================="
Write-Host " DESPLIEGUE GCP COMPLETADO"
Write-Host "=============================================="
Write-Host "Proyecto       : $env:GCP_PROJECT_ID"
Write-Host "Imagen         : $imageName"
Write-Host "Instancia      : $instanceName"
Write-Host "Tipo de VM     : $env:GCP_FINAL_MACHINE_TYPE"
Write-Host "Zona           : $env:GCP_ZONE"
Write-Host "IP publica     : $publicIp"
Write-Host "URL aplicacion : http://${publicIp}"
Write-Host "Health check   : $healthUrl"
Write-Host "HTTP           : OK (200)"
Write-Host "=============================================="
