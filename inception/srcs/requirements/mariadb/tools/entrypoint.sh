#!/bin/sh
set -eu

ROOT_PASSWORD="$(cat /run/secrets/db_root_password)"
DB_PASSWORD="$(cat /run/secrets/db_password)"

start_temp_server() {
	mariadbd --user=mysql --datadir=/var/lib/mysql --skip-networking --socket=/run/mysqld/mysqld.sock &
	pid="$!"

	for i in $(seq 1 30); do
		if mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1; then
			return 0
		fi
		if [ "$i" = "30" ]; then
			echo "MariaDB did not become ready during initialization" >&2
			exit 1
		fi
		sleep 1
	done
}

run_root_sql() {
	if mariadb --socket=/run/mysqld/mysqld.sock -uroot -p"${ROOT_PASSWORD}" -e "SELECT 1" >/dev/null 2>&1; then
		mariadb --socket=/run/mysqld/mysqld.sock -uroot -p"${ROOT_PASSWORD}"
	else
		mariadb --socket=/run/mysqld/mysqld.sock -uroot
	fi
}

if [ ! -d /var/lib/mysql/mysql ]; then
	chown -R mysql:mysql /var/lib/mysql /run/mysqld
	mariadb-install-db --user=mysql --datadir=/var/lib/mysql --skip-test-db >/dev/null
fi

chown -R mysql:mysql /var/lib/mysql /run/mysqld
start_temp_server

run_root_sql <<-SQL
	ALTER USER 'root'@'localhost' IDENTIFIED BY '${ROOT_PASSWORD}';
	DELETE FROM mysql.user WHERE User='';
	DROP DATABASE IF EXISTS test;
	CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
	CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${DB_PASSWORD}';
	ALTER USER '${MYSQL_USER}'@'%' IDENTIFIED BY '${DB_PASSWORD}';
	GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '${MYSQL_USER}'@'%';
	FLUSH PRIVILEGES;
SQL

mariadb-admin --socket=/run/mysqld/mysqld.sock -uroot -p"${ROOT_PASSWORD}" shutdown
wait "$pid"

exec "$@"
