# syntax=docker/dockerfile:1.7
ARG PHP_TAG=1.9-php8.4

############################
# Base runtime minimale (prod par défaut)
############################
FROM dunglas/frankenphp:${PHP_TAG} AS base

# Link to GitHub repository
LABEL org.opencontainers.image.source=https://github.com/YggdrasilCloud/docker

# Certaines images démarrent en www-data ; on passe root pour installer
USER root

# Extensions PHP strictement nécessaires
RUN install-php-extensions pdo_pgsql intl opcache zip redis gd bcmath

# Installer libvips pour la génération de thumbnails images
# Installer ffmpeg pour la génération de thumbnails vidéo
RUN apt-get update \
 && apt-get install -y --no-install-recommends libvips-tools ffmpeg \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Caddy/FrankenPHP
COPY --chown=www-data:www-data Caddyfile /etc/caddy/Caddyfile

# Config minimale
ENV SERVER_NAME=":8080" \
    SERVER_ROOT="/app/public" \
    PATH="/app/vendor/bin:${PATH}"

# Permissions minimales
RUN mkdir -p /var/www && chown -R www-data:www-data /var/www

# Runtime en www-data
USER www-data
EXPOSE 8080
CMD ["frankenphp", "run", "--config", "/etc/caddy/Caddyfile"]

############################
# Builder (temporaire, pour compiler l’app)
############################
FROM base AS builder

USER root

# Outils de build UNIQUEMENT pour cette étape
RUN apt-get update \
 && apt-get install -y --no-install-recommends git unzip \
 && rm -rf /var/lib/apt/lists/*

# Composer UNIQUEMENT pour le build
COPY --from=composer:2 /usr/bin/composer /usr/local/bin/composer

# Variables pour Composer durant le build
ENV COMPOSER_HOME=/var/www/.composer \
    COMPOSER_NO_INTERACTION=1

RUN mkdir -p /var/www/.composer \
 && chown -R www-data:www-data /var/www

# Installer les dépendances avec cache et secret GitHub optionnel
WORKDIR /app
COPY --chown=www-data:www-data composer.json composer.lock* symfony.lock* ./

USER www-data
RUN --mount=type=cache,target=/var/www/.composer/cache \
    --mount=type=secret,id=github_token \
    set -eux; \
    if [ -f /run/secrets/github_token ]; then \
      GITHUB_TOKEN="$(cat /run/secrets/github_token)"; \
      composer config -g github-oauth.github.com "$GITHUB_TOKEN"; \
    fi; \
    composer install --no-dev --prefer-dist --no-progress --no-interaction --no-scripts --optimize-autoloader

# Copier le code applicatif
USER root
COPY --chown=www-data:www-data . /app

# Optimisations finales (tolérantes aux variables manquantes)
USER www-data
ENV APP_ENV=prod
RUN if [ -f bin/console ]; then \
      bin/console cache:warmup || true; \
      bin/console assets:install || true; \
    fi

# Nettoyer les fichiers inutiles en prod
USER root
RUN rm -rf /app/.git \
    /app/.gitignore \
    /app/.env.local \
    /app/.env.*.local \
    /app/tests \
    /app/phpunit.xml* \
    /app/phpstan.neon* \
    /app/psalm.xml* \
    /app/.php-cs-fixer.* \
    /app/composer.json \
    /app/composer.lock \
    /app/symfony.lock \
    /var/www/.composer

############################
# Production (ultra-légère, SANS Composer)
############################
FROM base AS prod

ENV APP_ENV=prod \
    APP_DEBUG=0

# Réglages opcache pour la prod
USER root
RUN { \
      echo "opcache.enable=1"; \
      echo "opcache.enable_cli=0"; \
      echo "opcache.validate_timestamps=0"; \
      echo "opcache.preload_user=www-data"; \
    } > /usr/local/etc/php/conf.d/zz-opcache-prod.ini
USER www-data

# Copier UNIQUEMENT l'application prête à l'emploi
COPY --chown=www-data:www-data --from=builder /app /app

############################
# Développement (buildable seul, code monté en volume)
############################
FROM base AS dev

USER root

# Outils de dev + Xdebug
RUN apt-get update \
 && apt-get install -y --no-install-recommends git unzip wget make \
 && install-php-extensions xdebug \
 && rm -rf /var/lib/apt/lists/*

# Composer pour le dev
COPY --from=composer:2 /usr/bin/composer /usr/local/bin/composer

# Dummy symfony-cmd to prevent errors when using --no-plugins
# (Composer plugins provide symfony-cmd, but --no-plugins disables them)
RUN set -eux; \
    echo '#!/bin/sh' > /usr/local/bin/symfony-cmd; \
    echo 'exit 0' >> /usr/local/bin/symfony-cmd; \
    chmod 755 /usr/local/bin/symfony-cmd

# Configuration Xdebug
RUN { \
      echo "zend_extension=$(php-config --extension-dir)/xdebug.so"; \
      echo "xdebug.mode=debug,develop,coverage"; \
      echo "xdebug.start_with_request=yes"; \
      echo "xdebug.client_port=9003"; \
      echo "xdebug.client_host=host.docker.internal"; \
      echo "xdebug.discover_client_host=true"; \
    } > /usr/local/etc/php/conf.d/docker-php-ext-xdebug.ini

# Environnement dev
ENV APP_ENV=dev \
    APP_DEBUG=1 \
    XDEBUG_MODE=debug,develop \
    COMPOSER_HOME=/var/www/.composer \
    COMPOSER_NO_INTERACTION=1

# Entrypoint spécial dev (tokens, etc.)
COPY docker/entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh \
 && mkdir -p /var/www/.composer \
 && chown -R www-data:www-data /var/www

USER www-data
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
# En dev, le code sera monté via volume
