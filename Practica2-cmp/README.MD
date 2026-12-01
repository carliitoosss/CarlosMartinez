# Despliegue con Docker

Para el despliegue de este proyecto Symfony se utiliza Docker Compose con tres servicios:

- **db:** base de datos MariaDB 11.4.
- **symfony-app:** aplicación Symfony ejecutada con PHP-FPM.
- **proxy:** servidor Nginx encargado de gestionar las peticiones HTTPS y servir los archivos estáticos.

## Requisitos previos

- Tener instalado Docker Desktop o Docker Engine.
- Tener instalado Docker Compose.
- Tener libres los puertos 80 y 443.

## Configuración de las variables de entorno

Copiamos el archivo `.env.docker.dist`:

```bash
cp .env.docker.dist .env.docker
```

Modificamos las contraseñas de la base de datos y generamos el secreto de Symfony con el siguiente comando:

```bash
php -r "echo bin2hex(random_bytes(16)), PHP_EOL;"
```

Introducimos el resultado en la variable `APP_SECRET`.

El archivo `.env.docker` no se sube al repositorio, ya que contiene información privada.

## Construcción de las imágenes

```bash
docker compose build
```

## Arranque de los contenedores

```bash
docker compose up -d
```

## Comprobar el estado de los contenedores

```bash
docker compose ps
```

## Acceso a la aplicación

Una vez arrancados los contenedores, podemos acceder a la aplicación mediante HTTPS:

- https://localhost/tienda-online/pedidos

Al acceder por primera vez, el navegador mostrará un aviso de seguridad debido a que utilizamos un certificado autofirmado.

## Parar los contenedores

```bash
docker compose down
```

Este comando elimina los contenedores, pero mantiene los datos almacenados en los volúmenes.

## Volúmenes utilizados

- `db_data`: almacena los datos de MariaDB.
- `uploads`: permite compartir archivos entre Symfony y Nginx.
- `certs`: almacena los certificados generados por Nginx.

Actualmente, el proyecto no utiliza entidades ni permite la subida de archivos, pero ambos servicios y sus volúmenes están preparados para su uso.
