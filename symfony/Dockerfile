FROM composer:2 AS dependencies
WORKDIR /app
COPY composer.json composer.lock ./
RUN composer install --no-dev --no-interaction --prefer-dist --no-scripts

FROM dunglas/frankenphp:1-php8.5-bookworm
ENV XDG_CONFIG_HOME=/tmp/config XDG_DATA_HOME=/tmp/data
WORKDIR /app
COPY --from=dependencies /app/vendor ./vendor
COPY Caddyfile composer.json ./
COPY public/ public/
CMD ["frankenphp", "run", "--config", "/app/Caddyfile", "--adapter", "caddyfile"]
