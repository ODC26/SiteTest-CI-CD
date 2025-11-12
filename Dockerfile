# Étape 1 : build des dépendances
FROM composer:2 AS builder
WORKDIR /app
COPY . .
RUN composer install --no-dev --optimize-autoloader

# Étape 2 : image de production
FROM php:8.2-fpm-alpine
WORKDIR /var/www/html

# Installer les extensions système
RUN apk add --no-cache \
    libzip-dev zip unzip \
    libpng-dev libxml2-dev oniguruma-dev

RUN docker-php-ext-install pdo pdo_mysql mbstring zip xml

# Copier le code
COPY --from=builder /app /var/www/html

# Définir droits
RUN chown -R www-data:www-data /var/www/html/storage /var/www/html/bootstrap/cache \
    && chmod -R 775 /var/www/html/storage /var/www/html/bootstrap/cache

# Exposer le port 8000 pour Laravel
EXPOSE 8000

# Lancer Laravel au démarrage
CMD ["php", "artisan", "serve", "--host=0.0.0.0", "--port=8000"]
