# ==========================================
# ETAPA 1: base
# ==========================================

FROM php:8.3-fpm-alpine AS base

# Instalador de extensiones PHP
COPY --from=mlocati/php-extension-installer:2 /usr/bin/install-php-extensions /usr/local/bin/

# Instalamos las extensiones necesarias
RUN install-php-extensions pdo_mysql intl opcache zip

# Configuración de PHP para producción
RUN cp "$PHP_INI_DIR/php.ini-production" "$PHP_INI_DIR/php.ini"
COPY php/conf.d/app.ini $PHP_INI_DIR/conf.d/zz-app.ini

WORKDIR /var/www/html


# ==========================================
# ETAPA 2: build
# ==========================================

FROM base AS build

# Instalamos Composer
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

ENV APP_ENV=prod \
    COMPOSER_ALLOW_SUPERUSER=1

# Copiamos los ficheros de dependencias
COPY composer.json composer.lock symfony.* ./

RUN composer install --no-dev --no-scripts --no-autoloader --prefer-dist --no-progress --no-interaction

# Copiamos el código del proyecto
COPY . .

# Generamos el autoloader y compilamos los assets
RUN composer dump-autoload --no-dev --classmap-authoritative \
    && composer run-script --no-dev post-install-cmd \
    && if [ -f importmap.php ]; then php bin/console asset-map:compile; fi \
    && mkdir -p var public/uploads \
    && rm -rf var/cache/* var/log/*


# ==========================================
# ETAPA 3: app
# ==========================================

FROM base AS app

LABEL maintainer="cmarpin1102@g.educaand.es" \
      description="Practica2-cmp Symfony"

ENV APP_ENV=prod

# Copiamos el resultado de la etapa build
COPY --from=build --chown=www-data:www-data /var/www/html /var/www/html

# Script de arranque de Symfony
COPY php/docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh

RUN chmod +x /usr/local/bin/docker-entrypoint.sh

# Usuario sin privilegios
USER www-data

EXPOSE 9000

ENTRYPOINT ["docker-entrypoint.sh"]
CMD ["php-fpm"]


# ==========================================
# ETAPA 4: proxy
# ==========================================

FROM nginx:1.27-alpine AS proxy

# Instalamos OpenSSL para generar certificados
RUN apk add --no-cache openssl

# Copiamos los ficheros públicos de Symfony
COPY --from=build /var/www/html/public /var/www/html/public

# Creamos la carpeta uploads y asignamos permisos
RUN mkdir -p /var/www/html/public/uploads && chown -R 82:82 /var/www/html/public/uploads

# Configuración de Nginx
COPY nginx/nginx.conf /etc/nginx/nginx.conf

# Script de arranque del proxy
COPY nginx/docker-entrypoint.sh /docker-entrypoint.sh

RUN chmod +x /docker-entrypoint.sh

EXPOSE 80 443

ENTRYPOINT ["/docker-entrypoint.sh"]
