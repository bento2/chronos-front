FROM php:8.3-fpm

# Install system dependencies
RUN apt-get update && apt-get install -y \
    git \
    unzip \
    libicu-dev \
    libzip-dev \
    libpng-dev \
    libjpeg-dev \
    libfreetype6-dev \
    libonig-dev \
    libxml2-dev \
    python3 \
    python3-pip \
    python3-venv \
    && rm -rf /var/lib/apt/lists/*

# Install PHP extensions
RUN docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j$(nproc) \
    intl \
    opcache \
    zip \
    gd \
    mbstring \
    xml \
    ctype \
    iconv

# Install bmad-method (Alpha) - Temporarily disabled due to package not found
# RUN python3 -m venv /opt/bmad-venv \
#     && /opt/bmad-venv/bin/pip install bmad-method==6.0.0a0
# ENV PATH="/opt/bmad-venv/bin:$PATH"

# Install Redis and Xdebug extensions
RUN pecl install redis xdebug && docker-php-ext-enable redis xdebug

# Configure Xdebug (disabled by default via environment variable)
RUN echo "xdebug.mode=off" >> /usr/local/etc/php/conf.d/docker-php-ext-xdebug.ini \
    && echo "xdebug.client_host=host.docker.internal" >> /usr/local/etc/php/conf.d/docker-php-ext-xdebug.ini

# Install Composer
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# Set working directory
WORKDIR /var/www

# Create a non-root user (using UID 1000 from host)
RUN groupadd -g 1000 symfony && useradd -u 1000 -g symfony -m symfony
# Ensure var directory is writable
RUN mkdir -p var && chown -R symfony:symfony var

USER symfony

EXPOSE 9000
CMD ["php-fpm"]