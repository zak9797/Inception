#!/bin/sh
set -eu

DB_PASSWORD="$(cat /run/secrets/db_password)"
WP_ADMIN_PASSWORD="$(cat /run/secrets/wp_admin_password)"
WP_USER_PASSWORD="$(cat /run/secrets/wp_user_password)"

if [ ! -f /var/www/html/wp-settings.php ]; then
	cp -a /usr/src/wordpress/. /var/www/html/
	chown -R www-data:www-data /var/www/html
fi

for i in $(seq 1 60); do
	if mysqladmin ping -hmariadb -u"${MYSQL_USER}" -p"${DB_PASSWORD}" >/dev/null 2>&1; then
		break
	fi
	if [ "$i" = "60" ]; then
		echo "MariaDB was not reachable from WordPress" >&2
		exit 1
	fi
	sleep 1
done

if [ ! -f /var/www/html/wp-config.php ]; then
	wp config create \
		--path=/var/www/html \
		--dbname="${MYSQL_DATABASE}" \
		--dbuser="${MYSQL_USER}" \
		--dbpass="${DB_PASSWORD}" \
		--dbhost=mariadb:3306 \
		--skip-check \
		--allow-root
	chown www-data:www-data /var/www/html/wp-config.php
fi

if ! wp core is-installed --path=/var/www/html --allow-root >/dev/null 2>&1; then
	wp core install \
		--path=/var/www/html \
		--url="https://${DOMAIN_NAME}" \
		--title="${WP_TITLE}" \
		--admin_user="${WP_ADMIN_USER}" \
		--admin_password="${WP_ADMIN_PASSWORD}" \
		--admin_email="${WP_ADMIN_EMAIL}" \
		--skip-email \
		--allow-root

	wp user create "${WP_USER}" "${WP_USER_EMAIL}" \
		--path=/var/www/html \
		--user_pass="${WP_USER_PASSWORD}" \
		--role=author \
		--allow-root
fi

chown -R www-data:www-data /var/www/html
exec "$@"

