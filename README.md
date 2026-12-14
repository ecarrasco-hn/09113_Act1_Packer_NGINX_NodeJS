# Actividad 1 – Despliegue de NGINX y Node.js mediante Packer

## Maestría en DevOps – UNIR

**Asignatura:** 09113 – Herramientas DevOps  
**Estudiante:** Elvin Eric Carrasco Saravia

---

## 1. Descripción del proyecto

Este proyecto tiene como objetivo automatizar la construcción de imágenes de máquinas virtuales mediante **HashiCorp Packer**, incorporando un entorno de ejecución para una aplicación web desarrollada con Node.js y publicada mediante NGINX.

La solución contempla el despliegue en diferentes proveedores de servicios cloud, aplicando principios de automatización, infraestructura como código (IaC), reutilización de configuraciones y portabilidad entre plataformas.

### Proveedores cloud contemplados

- Amazon Web Services (AWS).
- Microsoft Azure.
- Google Cloud Platform (GCP).

## 2. Arquitectura de la solución

La solución utiliza los siguientes componentes:

| Componente | Responsabilidad |
|---|---|
| Packer | Automatización de la construcción de imágenes de máquinas virtuales. |
| Node.js | Ejecución del servidor de aplicaciones web. |
| NGINX | Servidor web y proxy inverso hacia Node.js. |
| PowerShell | Automatización de configuraciones y despliegues desde Windows. |
| Bash | Ejecución de scripts de instalación y configuración en Linux. |

### Flujo de funcionamiento

1. Packer inicia la construcción de una imagen en el proveedor cloud seleccionado.
2. Se instala el sistema operativo y las dependencias necesarias.
3. Se instala y configura Node.js.
4. Se instala y configura NGINX.
5. Se prepara la aplicación web.
6. Packer genera una imagen reutilizable.
7. Se despliega una instancia utilizando la imagen generada.
8. NGINX recibe las solicitudes HTTP y las redirige al servidor Node.js.

### Diagrama lógico

```text
              Usuario / Navegador
                       |
                       v
                 HTTP - Puerto 80
                       |
                       v
                    NGINX
                 Proxy inverso
                       |
                       v
                Node.js - 3000
                       |
                       v
                Aplicación Web
                       |
                       v
                  API /health
                  API /api/status
```

## 3. Estructura del proyecto

```text
09113_Act1_Packer_NGINX_NodeJS/
│
├── app/
│   ├── server.js
│   ├── README.md
│   └── public/
│       ├── app.js
│       ├── index.html
│       └── styles.css
│
├── config/
│   ├── aws-config.ps1
│   ├── azure-config.ps1
│   └── gcp-config.ps1
│
├── deploy/
│   ├── aws/
│   │   └── deploy-aws.ps1
│   ├── azure/
│   └── gcp/
│       └── deploy-gcp.ps1
│
├── docs/
│   └── evidencias/
│
├── packer/
│   ├── aws/
│   │   └── packer-aws.json
│   ├── azure/
│   │   └── packer-azure.json
│   └── gcp/
│       └── packer-gcp.json
│
├── scripts/
│   ├── configure_nginx.sh
│   ├── configure_nodejs.sh
│   └── install_dependencies.sh
│
├── .gitignore
└── README.md
```

## 4. Requisitos previos

Para trabajar con el proyecto se requieren las siguientes herramientas:

- Windows 11 o un entorno compatible.
- PowerShell.
- Git.
- HashiCorp Packer.
- Node.js.
- AWS CLI para AWS.
- Azure CLI para Azure.
- Google Cloud CLI para GCP.
- Cuenta y permisos adecuados en el proveedor cloud seleccionado.

Las versiones y configuraciones específicas pueden variar según el entorno de ejecución.

## 5. Aplicación web

La aplicación está desarrollada utilizando Node.js y módulos nativos, evitando dependencias externas innecesarias.

El servidor escucha en el puerto 3000.

### Endpoints disponibles

| Endpoint | Descripción |
|---|---|
| `/` | Página principal de la aplicación. |
| `/health` | Verificación del estado del servicio. |
| `/api/status` | Información dinámica del entorno de ejecución. |

La interfaz presenta información como:

- Identificación de la actividad académica.
- Nombre del estudiante.
- Fecha y hora.
- Proveedor cloud detectado.
- Identificador de instancia.
- Región.
- Sistema operativo.
- Versión de Node.js.
- Versión y estado de NGINX.

## 6. Construcción de imágenes con Packer

El proyecto mantiene plantillas independientes para cada proveedor cloud.

### AWS

```powershell
packer build .\packer\aws\packer-aws.json
```

### Azure

```powershell
packer build .\packer\azure\packer-azure.json
```

### Google Cloud

```powershell
packer build .\packer\gcp\packer-gcp.json
```

La ejecución de cada plantilla requiere las credenciales, permisos, variables y configuraciones correspondientes al proveedor seleccionado.

## 7. Despliegue

Los scripts de automatización se encuentran organizados por proveedor:

- `deploy/aws/`
- `deploy/azure/`
- `deploy/gcp/`

Cada procedimiento utiliza la imagen previamente generada por Packer y las configuraciones específicas de su plataforma.

Consultar los scripts correspondientes antes de ejecutar un despliegue.

## 8. Seguridad

El proyecto contempla las siguientes prácticas de seguridad:

- No almacenar credenciales directamente en las plantillas Packer.
- Utilizar perfiles, variables de entorno o mecanismos de autenticación propios de cada proveedor.
- Aplicar el principio de mínimo privilegio.
- Excluir archivos de credenciales y claves privadas del control de versiones.
- Evitar publicar identificadores y datos sensibles de infraestructura.
- Mantener protegido el repositorio durante el desarrollo de la actividad.

**Importante:** nunca incorporar credenciales reales, archivos de claves privadas o tokens de acceso al repositorio.

## 9. Evidencias académicas

Las capturas de pantalla y evidencias de ejecución se organizan en:

```text
docs/evidencias/
```

Esta carpeta permite documentar los procesos de construcción de imágenes, despliegues y validación de la aplicación en los proveedores cloud.

## 10. Objetivos de aprendizaje

Mediante el desarrollo de esta actividad se busca demostrar:

- Uso de Packer para automatizar la construcción de imágenes.
- Aplicación de conceptos de Infraestructura como Código.
- Configuración automatizada de servidores Linux.
- Integración de Node.js y NGINX.
- Automatización de despliegues multicloud.
- Organización de código y scripts de infraestructura.
- Aplicación de buenas prácticas de seguridad.
- Uso de Git y GitHub para el control de versiones.

---

## Autor

**Elvin Eric Carrasco Saravia**

Maestría en DevOps – UNIR

**Actividad 1 – Herramientas DevOps**