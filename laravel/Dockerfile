FROM composer:2 AS dependencies

WORKDIR /app
COPY composer.json composer.lock ./
RUN composer install --no-dev --no-interaction --prefer-dist --no-scripts

FROM dunglas/frankenphp:1-php8.4-bookworm

ENV XDG_CONFIG_HOME=/tmp/laravel-config \
    XDG_DATA_HOME=/tmp/laravel-data \
    LOG_CHANNEL=stderr \
    CACHE_STORE=array \
    SESSION_DRIVER=array

WORKDIR /app
COPY --from=dependencies /app/vendor ./vendor
COPY Caddyfile artisan ./
COPY bootstrap/ ./bootstrap/
COPY public/ ./public/
RUN mkdir -p bootstrap/cache && php artisan package:discover

CMD ["frankenphp", "run", "--config", "/app/Caddyfile", "--adapter", "caddyfile"]
