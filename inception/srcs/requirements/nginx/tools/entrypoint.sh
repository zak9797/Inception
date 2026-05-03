#!/bin/sh
set -eu

if [ ! -f /etc/nginx/ssl/inception.crt ] || [ ! -f /etc/nginx/ssl/inception.key ]; then
	openssl req -x509 -nodes -newkey rsa:2048 -days 365 \
		-keyout /etc/nginx/ssl/inception.key \
		-out /etc/nginx/ssl/inception.crt \
		-subj "/CN=${DOMAIN_NAME}"
fi

sed -i "s/server_name .*/server_name ${DOMAIN_NAME};/" /etc/nginx/conf.d/default.conf
exec "$@"

