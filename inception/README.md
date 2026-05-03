*This project has been created as part of the 42 curriculum by zsalah.*

## Description

Inception builds a small Docker Compose infrastructure made of three services:

- `nginx`: the only public entrypoint, exposed on port `443` with TLSv1.2/TLSv1.3.
- `wordpress`: WordPress running with PHP-FPM only.
- `mariadb`: the database server only.

Each service has its own Dockerfile and dedicated container. Images are built locally from `debian:bookworm-slim`; ready-made service images are not used. The stack uses one private Docker bridge network and two named volumes for persistent data.

## Project Description

Docker is used to package each service with only the dependencies it needs. The sources are stored in `srcs/requirements`: one directory per service, with configuration files and startup scripts. The Compose file connects the services through the `inception` network and keeps NGINX as the only host-facing service.

Main design choices:

- Debian Bookworm is used as the base image because it is stable, compact enough for this project, and has maintained packages for NGINX, MariaDB, PHP-FPM, and PHP extensions.
- NGINX serves WordPress files from a read-only mount of the WordPress named volume and forwards PHP requests to the WordPress PHP-FPM container.
- WordPress initialization is idempotent: files, configuration, database installation, and users are created only when missing.
- MariaDB initializes its data directory only once and then runs `mariadbd` in the foreground as PID 1.

Comparison:

- Virtual Machines vs Docker: VMs virtualize a complete operating system; Docker containers share the host kernel and isolate processes with lighter resource usage.
- Secrets vs Environment Variables: environment variables are useful for non-sensitive configuration, while Docker secrets are better for passwords because they are mounted as files and kept out of image layers.
- Docker Network vs Host Network: a Docker bridge network isolates services and gives them internal DNS names; host networking removes that isolation and is forbidden here.
- Docker Volumes vs Bind Mounts: Docker named volumes are managed by Docker and persist container data; bind mounts expose arbitrary host paths. This project uses named volumes configured to store data under `/home/zsalah/data`.

## Instructions

Make sure Docker and Docker Compose are available, then run:

```sh
make
```

The website is available at:

```text
https://zsalah.42.fr
```

Add this entry to `/etc/hosts` if your VM does not already resolve the domain:

```text
127.0.0.1 zsalah.42.fr
```

Useful commands:

```sh
make status
make logs
make down
make re
make fclean
```

## Resources

- Docker documentation: https://docs.docker.com/
- Docker Compose file reference: https://docs.docker.com/reference/compose-file/
- NGINX documentation: https://nginx.org/en/docs/
- MariaDB documentation: https://mariadb.com/kb/en/documentation/
- WordPress documentation: https://developer.wordpress.org/
- PHP-FPM documentation: https://www.php.net/manual/en/install.fpm.php

AI was used to scaffold the Dockerfiles, Compose configuration, initialization scripts, Makefile, and documentation, then to reason about the mandatory constraints and test-readiness of the stack.

