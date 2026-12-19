FROM php:8.2-apache

RUN docker-php-ext-install mysqli \
    && groupadd --gid 10001 storeapp \
    && useradd --uid 10001 --gid storeapp --create-home --shell /usr/sbin/nologin storeapp \
    && sed -ri 's/Listen 80/Listen 8080/' /etc/apache2/ports.conf \
    && sed -ri 's/<VirtualHost \*:80>/<VirtualHost *:8080>/' /etc/apache2/sites-available/000-default.conf \
    && mkdir -p /tmp/apache2 /tmp/php-sessions \
    && chown -R storeapp:storeapp /tmp/apache2 /tmp/php-sessions

ENV APACHE_RUN_USER=storeapp \
    APACHE_RUN_GROUP=storeapp \
    APACHE_PID_FILE=/tmp/apache2/apache2.pid \
    APACHE_RUN_DIR=/tmp/apache2 \
    APACHE_LOCK_DIR=/tmp/apache2

WORKDIR /var/www/html/classic-php-store
COPY --chown=storeapp:storeapp . /var/www/html/classic-php-store/

RUN printf '%s\n' 'session.save_path="/tmp/php-sessions"' > /usr/local/etc/php/conf.d/session-save-path.ini

EXPOSE 8080
USER storeapp
CMD ["apache2-foreground"]
