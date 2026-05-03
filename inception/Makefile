NAME = inception
COMPOSE_FILE = srcs/docker-compose.yml
COMPOSE_BIN := $(shell if docker compose version >/dev/null 2>&1; then printf "docker compose"; elif command -v docker-compose >/dev/null 2>&1 && docker-compose version >/dev/null 2>&1; then printf "docker-compose"; else printf "docker compose"; fi)
COMPOSE = $(COMPOSE_BIN) -f $(COMPOSE_FILE)
DATA_DIR = /home/zsalah/data

.PHONY: all up build down stop clean fclean re status logs ps prepare

all: up

prepare:
	mkdir -p $(DATA_DIR)/wordpress_data $(DATA_DIR)/mariadb_data

up: prepare
	$(COMPOSE) --env-file srcs/.env up -d --build

build: prepare
	$(COMPOSE) --env-file srcs/.env build

down:
	$(COMPOSE) --env-file srcs/.env down

stop:
	$(COMPOSE) --env-file srcs/.env stop

clean:
	$(COMPOSE) --env-file srcs/.env down --remove-orphans

fclean:
	$(COMPOSE) --env-file srcs/.env down -v --remove-orphans --rmi local

re: fclean all

status ps:
	$(COMPOSE) --env-file srcs/.env ps

logs:
	$(COMPOSE) --env-file srcs/.env logs -f
