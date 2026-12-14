
# ============================================================
# UNIR - Actividad 1
# Configuracion centralizada para AWS
# Herramientas DevOps - 09113
# ============================================================

# ------------------------------------------------------------
# 1. Credenciales y contexto AWS
# ------------------------------------------------------------

$env:AWS_PROFILE = "unir-09113-packer-iam"
$env:AWS_REGION = "us-east-1"
$env:AWS_DEFAULT_REGION = $env:AWS_REGION

# ------------------------------------------------------------
# 2. Configuracion para construccion de AMI con Packer
# ------------------------------------------------------------

$env:SOURCE_AMI = "ami-0a084a1652a5603a3"
$env:PACKER_INSTANCE_TYPE = "t2.micro"
$env:PACKER_SUBNET_ID = "subnet-0ab1f65ce000831e5"

$env:AMI_NAME = "unir-09113-actividad1-nginx-nodejs"

# ------------------------------------------------------------
# 3. Configuracion para despliegue de instancia EC2
# ------------------------------------------------------------

$env:EC2_INSTANCE_TYPE = "t2.micro"
$env:EC2_SUBNET_ID = "subnet-0ab1f65ce000831e5"
$env:EC2_SECURITY_GROUP_ID = "sg-005f2415351a598d9"

$env:EC2_INSTANCE_NAME = "UNIR-Actividad1-Nginx-NodeJS"

# ============================================================
# Fin de configuracion
# ============================================================

Write-Host "Configuracion AWS cargada correctamente." -ForegroundColor Green
Write-Host "Perfil: $env:AWS_PROFILE"
Write-Host "Region: $env:AWS_REGION"
Write-Host "Tipo de instancia: $env:EC2_INSTANCE_TYPE"
