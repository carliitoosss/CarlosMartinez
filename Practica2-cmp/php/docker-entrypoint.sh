#!/bin/sh

# Script de arranque del contenedor de la aplicación Symfony.
set -e

# Solo preparamos la app cuando se arranca PHP-FPM
if [ "$1" = "php-fpm" ]; then

    echo "[app] Calentando la caché de Symfony (APP_ENV=$APP_ENV)..."
    php bin/console cache:warmup --no-interaction

    # Las migraciones crean/actualizan las tablas en la BD.
    if [ -d migrations ]; then
        echo "[app] Ejecutando migraciones de Doctrine..."
        php bin/console doctrine:migrations:migrate --no-interaction --allow-no-migration
    fi

fi

# Sustituimos el script por el proceso principal (php-fpm).
exec "$@"
