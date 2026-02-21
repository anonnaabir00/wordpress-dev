FROM wordpress:latest

# Install system dependencies
RUN apt-get update && apt-get install -y \
    git \
    unzip \
    zip \
    curl \
    nano \
    vim \
    && rm -rf /var/lib/apt/lists/*

# Install WP CLI
RUN curl -O https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
    && chmod +x wp-cli.phar \
    && mv wp-cli.phar /usr/local/bin/wp

# Install Xdebug
RUN pecl install xdebug \
    && docker-php-ext-enable xdebug

# Install additional PHP extensions for plugin development
RUN docker-php-ext-install mysqli pdo pdo_mysql

# Set working directory
WORKDIR /var/www/html

# Copy PHP configuration
COPY php/local.ini /usr/local/etc/php/conf.d/local.ini
