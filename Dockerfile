FROM php:8.4-fpm AS base

# Arguments
ARG user=laravel
ARG uid=1000

# Create system user to run Composer and Artisan
RUN useradd -G www-data,root -u $uid -d /home/$user $user && \
    mkdir -p /home/$user/.composer && \
    chown -R $user:$user /home/$user

# Install system dependencies
RUN apt-get update && apt-get install -y \
    git \
    curl \
    libicu-dev \
    libpng-dev \
    libonig-dev \
    libxml2-dev \
    libzip-dev \
    zip unzip \
    nginx \
    supervisor \
 && apt-get clean && rm -rf /var/lib/apt/lists/*

# Configure PHP extensions
RUN docker-php-ext-configure intl \
 && docker-php-ext-install pdo_mysql mbstring exif intl pcntl bcmath gd zip

# Install Composer
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# Set working directory
WORKDIR /var/www

# Copy all source code (including artisan)
COPY . .

# Set permissions for Laravel writable dirs
RUN chown -R www-data:www-data /var/www/storage /var/www/bootstrap/cache \
    && chmod -R 775 /var/www/storage /var/www/bootstrap/cache

# Install PHP dependencies (artisan is already available here)
RUN composer install --no-dev --optimize-autoloader

# Nginx config
RUN rm /etc/nginx/sites-enabled/default
COPY ./docker/nginx/default.conf /etc/nginx/conf.d/default.conf

# Supervisor config to run php-fpm + nginx together
COPY ./docker/supervisord.conf /etc/supervisor/conf.d/supervisord.conf

# Expose port
EXPOSE 80

# Start Supervisor (which runs nginx + php-fpm)
CMD ["/usr/bin/supervisord", "-c", "/etc/supervisor/conf.d/supervisord.conf"]
