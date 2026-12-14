# Actividad 1 - UNIR Herramientas DevOps

Aplicación web sencilla para mostrar el nombre del alumno y verificar el despliegue de Node.js detrás de Nginx.

## Estructura

- `server.js`: servidor HTTP Node.js y endpoint `/api/status`.
- `public/index.html`: estructura de la página.
- `public/styles.css`: estilos visuales.
- `public/app.js`: consulta periódica de los datos dinámicos.
- `/health`: comprobación básica de salud.
- `/api/status`: información del sistema, Node.js, Nginx y metadatos EC2 (IMDSv2).

## Requisitos

- Node.js 18 o superior.
- Ubuntu para obtener los datos de `/etc/os-release` y `systemctl`.
- Nginx instalado para mostrar su versión y estado.
- En AWS EC2, IMDSv2 habilitado para detectar instancia y región.

No requiere `npm install` ni dependencias externas.

## Prueba local

Desde la carpeta del proyecto:

```bash
node server.js
```

Abrir `http://127.0.0.1:3000`. La aplicación escucha solo en localhost para que Nginx sea el punto de entrada público.

## Nginx como proxy inverso

Crear `/etc/nginx/sites-available/actividad1` con:

```nginx
server {
    listen 80;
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
```

Activar y validar:

```bash
sudo ln -s /etc/nginx/sites-available/actividad1 /etc/nginx/sites-enabled/actividad1
sudo nginx -t
sudo systemctl reload nginx
```

## Consideraciones

- El indicador general se marca activo solo cuando el proceso Node.js responde y `systemctl` confirma Nginx como activo.
- El identificador y la región EC2 se consultan usando IMDSv2. No se consultan ni exponen credenciales AWS.
- En entornos distintos de EC2, la plataforma y los metadatos aparecerán como no disponibles. La interfaz puede ampliarse después para Azure.
- La hora se presenta en la zona horaria de Honduras; el servidor conserva el timestamp ISO.
- La página es una base de trabajo. Antes de crear la AMI con Packer verificaremos la configuración de servicio, permisos y reglas de red.
