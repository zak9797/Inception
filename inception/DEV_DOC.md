# Developer Documentation

## Environment Setup

Prerequisites:

- A Linux VM or WSL distribution with Docker.
- Docker Compose available as `docker compose`.
- Permission to use the Docker daemon.
- Port `443` free on the host.

Project layout:

```text
Makefile
secrets/
srcs/.env
srcs/docker-compose.yml
srcs/requirements/mariadb
srcs/requirements/nginx
srcs/requirements/wordpress
```

Create or edit local secrets in `secrets/`:

```text
db_root_password.txt
db_password.txt
wp_admin_password.txt
wp_user_password.txt
```

Keep non-sensitive configuration in `srcs/.env`.

## Build And Launch

Build and start:

```sh
make
```

Rebuild:

```sh
make build
make up
```

Stop:

```sh
make down
```

Full cleanup:

```sh
make fclean
```

## Docker Commands

Inspect containers:

```sh
docker ps -a
```

Inspect project network:

```sh
docker network inspect inception
```

Inspect named volumes:

```sh
docker volume inspect mariadb_data wordpress_data
```

Open a MariaDB shell:

```sh
docker exec -it mariadb mariadb -u wp_user -p wordpress
```

## Persistence

The two named volumes are:

- `mariadb_data`, mounted at `/var/lib/mysql`.
- `wordpress_data`, mounted at `/var/www/html`.

They are configured as Docker named volumes and store their host data under:

```text
/home/zsalah/data/mariadb_data
/home/zsalah/data/wordpress_data
```

Container removal does not delete this data. `make fclean` removes Docker volumes, but host files may still remain depending on filesystem ownership.

