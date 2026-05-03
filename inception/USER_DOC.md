# User Documentation

## Services

This stack provides:

- A secure NGINX web entrypoint on port `443`.
- A WordPress website served through PHP-FPM.
- A MariaDB database used by WordPress.

NGINX is the only service exposed to the host. WordPress and MariaDB are reachable only inside the Docker network.

## Start And Stop

Start the project:

```sh
make
```

Stop running containers:

```sh
make stop
```

Stop and remove containers:

```sh
make down
```

Remove containers, images built by the project, and named volumes:

```sh
make fclean
```

## Access

Website:

```text
https://zsalah.42.fr
```

WordPress administration panel:

```text
https://zsalah.42.fr/wp-admin
```

If the domain does not resolve, add this to `/etc/hosts`:

```text
127.0.0.1 zsalah.42.fr
```

## Credentials

Credentials are stored locally in the `secrets/` directory. They are mounted into containers as Docker secrets and are ignored by git.

The configured WordPress administrator username is stored in `srcs/.env` as `WP_ADMIN_USER`. Passwords are in the matching secret files.

## Health Checks

Check running services:

```sh
make status
```

View logs:

```sh
make logs
```

Check volumes:

```sh
docker volume ls
```

Check that only port `443` is published:

```sh
docker ps
```

