# ============================================================
# UNIR - Actividad 1
# Despliegue Automatico de EC2 a partir del AMI 
# Herramientas DevOps - 09113
# ============================================================

param(    
    [string]$AmiId = ""
)

$ErrorActionPreference = "Stop"

# ============================================================
# 0. Obtener identificador de AMI desde manifest.json
# ============================================================

if ([string]::IsNullOrWhiteSpace($AmiId)) {

    Write-Host "`nObteniendo identificador de AMI desde manifest.json..."

    $manifestPath = Join-Path (Get-Location) "manifest.json"

    if (-not (Test-Path $manifestPath)) {
        throw "ERROR: No se encontro el archivo manifest.json."
    }   

    $manifest = Get-Content $manifestPath -Raw | ConvertFrom-Json

    $AmiId = $manifest.builds[-1].artifact_id

    if ($AmiId -match ":") {
        $AmiId = ($AmiId -split ":")[-1]
    }

    Write-Host "AMI obtenida del manifiesto: $AmiId" -ForegroundColor Green
}


# ============================================================
# 1. Validar variables de configuracion
# ============================================================

$requiredVariables = @(
    "AWS_PROFILE",
    "AWS_REGION",
    "EC2_INSTANCE_TYPE",
    "EC2_SUBNET_ID",
    "EC2_SECURITY_GROUP_ID",
    "EC2_INSTANCE_NAME"
)

foreach ($variable in $requiredVariables) {
    if ([string]::IsNullOrWhiteSpace(
            [Environment]::GetEnvironmentVariable($variable)
        )) {
        throw "ERROR: No esta definida la variable: $variable"
    }
}

# ============================================================
# 2. Normalizar y validar identificador de AMI
# ============================================================
if ($AmiId -match ":") {
    $AmiId = ($AmiId -split ":")[-1]
}

if ([string]::IsNullOrWhiteSpace($AmiId)) {
    throw "ERROR: No se recibio un identificador de AMI."
}

if ($AmiId -notmatch "^ami-[a-f0-9]+$") {
    throw "ERROR: Identificador de AMI no valido: $AmiId"
}

Write-Host "AMI validada: $AmiId" -ForegroundColor Green




# ============================================================
# 3. Verificar existencia y disponibilidad de la AMI en AWS
# ============================================================

Write-Host "`nVerificando disponibilidad de la AMI en AWS..."

$imageJson = aws ec2 describe-images `
    --image-ids $AmiId `
    --region $env:AWS_REGION `
    --profile $env:AWS_PROFILE `
    --query "Images[0].[ImageId,State]" `
    --output json

if ($LASTEXITCODE -ne 0) {
    throw "ERROR: No fue posible consultar la AMI $AmiId en AWS."
}

$image = $imageJson | ConvertFrom-Json

if (-not $image -or $image.Count -lt 2) {
    throw "ERROR: AWS no devolvio informacion valida de la AMI."
}

$imageState = $image[1]

if ($imageState -ne "available") {
    throw "ERROR: La AMI $AmiId no esta disponible. Estado: $imageState"
}

Write-Host "AMI disponible: $AmiId" -ForegroundColor Green


# ============================================================
# 4. Despliegue de instancia EC2 a partir de la AMI
# ============================================================

Write-Host "============================================"
Write-Host " DESPLIEGUE AUTOMATICO - AWS EC2"
Write-Host "============================================"

Write-Host "AMI: $AmiId"
Write-Host "Region: $env:AWS_REGION"
Write-Host "Tipo de instancia: $env:EC2_INSTANCE_TYPE"

# Configuracion de lanzamiento
$instanceParameters = @{
    ImageId           = $AmiId
    InstanceType      = $env:EC2_INSTANCE_TYPE
    SubnetId          = $env:EC2_SUBNET_ID
    SecurityGroupIds  = @($env:EC2_SECURITY_GROUP_ID)
    MinCount          = 1
    MaxCount          = 1
    
    TagSpecifications = @(
        @{
            ResourceType = "instance"
            Tags         = @(
                @{
                    Key   = "Name"
                    Value = $env:EC2_INSTANCE_NAME
                },
                @{
                    Key   = "Project"
                    Value = "09113-Actividad1"
                },
                @{
                    Key   = "ManagedBy"
                    Value = "Packer"
                }
            )
        }
    )
}


Write-Host "`nLanzando instancia EC2..."

# Generar archivo JSON temporal para AWS CLI
$instanceParametersJson = $instanceParameters |
ConvertTo-Json -Depth 10

$parametersFile = Join-Path $env:TEMP "ec2-run-instances.json"

[System.IO.File]::WriteAllText(
    $parametersFile,
    $instanceParametersJson,
    [System.Text.UTF8Encoding]::new($false)
)

if (-not (Test-Path $parametersFile)) {
    throw "ERROR: No fue posible generar el archivo JSON temporal."
}

try {
    $null = Get-Content $parametersFile -Raw |
    ConvertFrom-Json -ErrorAction Stop
}
catch {
    Remove-Item $parametersFile -ErrorAction SilentlyContinue
    throw "ERROR: El archivo JSON generado no tiene un formato valido."
}

# Ejecutar lanzamiento de EC2 utilizando el archivo JSON
$resultJson = aws ec2 run-instances `
    --cli-input-json "file://$parametersFile" `
    --region $env:AWS_REGION `
    --profile $env:AWS_PROFILE `
    --output json

$awsExitCode = $LASTEXITCODE

# Eliminar archivo temporal
Remove-Item $parametersFile -ErrorAction SilentlyContinue

if ($awsExitCode -ne 0) {
    throw "ERROR: AWS CLI no pudo lanzar la instancia EC2."
}

try {
    $result = $resultJson | ConvertFrom-Json -ErrorAction Stop
}
catch {
    throw "ERROR: No fue posible interpretar la respuesta JSON de AWS."
}

if (-not $result.Instances -or -not $result.Instances[0].InstanceId) {
    throw "ERROR: AWS no devolvio un identificador de instancia."
}

$instanceId = $result.Instances[0].InstanceId

Write-Host "Instancia creada: $instanceId" -ForegroundColor Green

# Esperar estado running
Write-Host "`nEsperando que EC2 este en estado running..."

aws ec2 wait instance-running `
    --instance-ids $instanceId `
    --region $env:AWS_REGION `
    --profile $env:AWS_PROFILE

if ($LASTEXITCODE -ne 0) {
    throw "La instancia no alcanzo el estado running."
}

# Esperar controles de estado
Write-Host "Esperando controles de estado de EC2..."

aws ec2 wait instance-status-ok `
    --instance-ids $instanceId `
    --region $env:AWS_REGION `
    --profile $env:AWS_PROFILE

if ($LASTEXITCODE -ne 0) {
    throw "Los controles de estado de EC2 no fueron satisfactorios."
}

# Obtener IP publica
$instance = aws ec2 describe-instances `
    --instance-ids $instanceId `
    --region $env:AWS_REGION `
    --profile $env:AWS_PROFILE `
    --query "Reservations[0].Instances[0].[PublicIpAddress,State.Name]" `
    --output text

if ($LASTEXITCODE -ne 0) {
    throw "No fue posible consultar la instancia."
}

$instanceData = $instance -split "`t"
$publicIp = $instanceData[0]
$state = $instanceData[1]

if ([string]::IsNullOrWhiteSpace($publicIp) -or $publicIp -eq "None") {
    throw "ERROR: La instancia no tiene una direccion IP publica asignada."
}


Write-Host "`n============================================"
Write-Host " DESPLIEGUE FINALIZADO"
Write-Host "============================================"
Write-Host "Instancia: $instanceId"
Write-Host "Estado: $state"
Write-Host "IP publica: $publicIp"
Write-Host "URL: http://$publicIp"
Write-Host "============================================"
