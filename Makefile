DOCKER_COMPOSE = docker compose
PHP_CONT = chronos_app

.PHONY: help up down build bash composer console

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}'

up: ## Start the project
	$(DOCKER_COMPOSE) up -d

down: ## Stop the project
	$(DOCKER_COMPOSE) down

build: ## Build the project
	$(DOCKER_COMPOSE) build

bash: ## Login to PHP container
	$(DOCKER_COMPOSE) exec -u symfony app bash

composer: ## Run composer (usage: make composer ARGS="install")
	$(DOCKER_COMPOSE) exec -u symfony app composer $(ARGS)

console: ## Run symfony console (usage: make console ARGS="cache:clear")
	$(DOCKER_COMPOSE) exec -u symfony app bin/console $(ARGS)

setup: ## Initial project setup
	$(DOCKER_COMPOSE) up -d --build
	$(MAKE) composer ARGS="install"
	$(MAKE) console ARGS="cache:clear"