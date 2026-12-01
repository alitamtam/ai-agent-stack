COMPOSE := docker compose
GPU_COMPOSE := $(COMPOSE) -f docker-compose.yml -f docker-compose.gpu.yml

.DEFAULT_GOAL := help
.PHONY: help setup up up-gpu models down logs ps update validate

help: ## Show this help
	@grep -E '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk -F ':.*## ' '{printf "  %-10s %s\n", $$1, $$2}'

setup: ## Create .env with random secrets
	@./scripts/setup.sh

up: ## Start the stack
	$(COMPOSE) up -d

up-gpu: ## Start the stack with NVIDIA GPU support
	$(GPU_COMPOSE) up -d

models: ## Pull the models in the active LiteLLM config
	@./scripts/pull-models.sh

down: ## Stop the stack (data is kept)
	$(COMPOSE) down

logs: ## Follow logs
	$(COMPOSE) logs -f

ps: ## Show container status
	$(COMPOSE) ps

update: ## Pull newer images (run `make up` or `make up-gpu` to apply)
	$(COMPOSE) pull

validate: ## Check the Compose files
	$(COMPOSE) config -q
	$(GPU_COMPOSE) config -q
