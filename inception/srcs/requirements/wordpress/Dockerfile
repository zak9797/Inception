FROM debian:bookworm-slim

RUN apt-get update \
	&& apt-get install -y --no-install-recommends \
		ca-certificates curl default-mysql-client php8.2-fpm php8.2-mysqli php8.2-curl php8.2-xml php8.2-mbstring php8.2-zip php8.2-gd \
	&& rm -rf /var/lib/apt/lists/* \
	&& mkdir -p /run/php /usr/src/wordpress /var/www/html \
	&& curl -fsSL https://wordpress.org/wordpress-6.8.1.tar.gz -o /tmp/wordpress.tar.gz \
	&& tar -xzf /tmp/wordpress.tar.gz -C /usr/src/wordpress --strip-components=1 \
	&& rm /tmp/wordpress.tar.gz \
	&& curl -fsSL https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar -o /usr/local/bin/wp \
	&& chmod +x /usr/local/bin/wp \
	&& chown -R www-data:www-data /usr/src/wordpress /var/www/html /run/php

COPY conf/www.conf /etc/php/8.2/fpm/pool.d/www.conf
COPY tools/entrypoint.sh /usr/local/bin/wordpress-entrypoint.sh

RUN chmod +x /usr/local/bin/wordpress-entrypoint.sh

EXPOSE 9000

ENTRYPOINT ["/usr/local/bin/wordpress-entrypoint.sh"]
CMD ["php-fpm8.2", "-F"]

