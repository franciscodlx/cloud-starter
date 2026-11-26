# Atajos de desarrollo. Todo lo que hace el CI se puede reproducir en local.
.DEFAULT_GOAL := help
CLOUD ?= aws
ENV   ?= dev

help: ## Lista los comandos
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-16s\033[0m %s\n", $$1, $$2}'

install: ## Instala dependencias y hooks de git
	pnpm install

dev: ## App en modo watch (exporta OTel a localhost:4318)
	pnpm dev

up: ## Levanta app + stack de observabilidad (Grafana en :3000)
	docker compose up -d --build

down: ## Detiene el entorno local
	docker compose down

verify: ## Gates de la app: formato, lint, tipos, tests + cobertura
	pnpm verify

iac-check: ## Gates de IaC: fmt, contrato, validate
	tofu fmt -check -recursive infra
	./scripts/check-iac-contract.sh
	@for d in infra/stacks/* infra/bootstrap/*; do tofu -chdir=$$d init -backend=false -input=false >/dev/null && tofu -chdir=$$d validate; done

ci: verify iac-check ## Ejecuta localmente lo esencial del CI
	actionlint

plan: ## Plan de un stack: make plan CLOUD=azure ENV=prod
	./scripts/tofu.sh $(CLOUD) $(ENV) plan

apply: ## Aplica el último plan: make apply CLOUD=aws ENV=dev
	./scripts/tofu.sh $(CLOUD) $(ENV) apply

smoke: ## Smoke test contra una URL: make smoke URL=https://...
	./scripts/smoke-test.sh $(URL)

.PHONY: help install dev up down verify iac-check ci plan apply smoke
