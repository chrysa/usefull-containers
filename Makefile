#!make
# makefile-tier: infra
ifneq (,)
	$(error This Makefile requires GNU Make)
endif

# ─── Variables ────────────────────────────────────────────────────────────────
PROJECT_NAME ?= usefull-containers

include $(shell find . -type f \( -name "*.Makefile" -o -name "*.makefile" \) \
	-not -path "*/\.*" 2>/dev/null | sort | xargs -I{} echo " {}" | tr -d '\n')

.DEFAULT_GOAL := help

.PHONY: $(shell grep -hE '^[a-zA-Z0-9_-]+:.*?## .*$$' \
	$(shell find . -type f \( -name "*.Makefile" -o -name "*.makefile" \) \
		-not -path "*/\.*" 2>/dev/null) \
	$(MAKEFILE_LIST) 2>/dev/null | sort -u | cut -d":" -f1 | tr "\n" " ")

help: ## Display this help message
	@echo "==================================================================="
	@echo "  $(PROJECT_NAME)"
	@echo "==================================================================="
	@echo ""
	@echo "Available commands:"
	@echo ""
	@for file in $$(find . -type f \( -name "*.Makefile" -o -name "*.makefile" \) \
			-not -path "*/\.*" 2>/dev/null | sort); do \
		category=$$(basename "$$file" .Makefile); \
		case "$$category" in \
			development) icon="⚡" ;; \
			docker)      icon="🐳" ;; \
			quality)     icon="🔍" ;; \
			tests)       icon="🧪" ;; \
			tools)       icon="🔧" ;; \
			project)     icon="🚀" ;; \
			ci|cicd)     icon="⚙️ " ;; \
			lint)        icon="🧹" ;; \
			secrets)     icon="🔐" ;; \
			*)           icon="📌" ;; \
		esac; \
		matches=$$(grep -cE '^[a-zA-Z0-9_-]+:.*?## .*$$' "$$file" 2>/dev/null || echo 0); \
		if [ "$$matches" -gt 0 ]; then \
			echo "$$icon $$(echo $$category | tr '[:lower:]' '[:upper:]'):"; \
			grep -E '^[a-zA-Z0-9_-]+:.*?## .*$$' "$$file" 2>/dev/null | sort | \
				awk 'BEGIN {FS = ":.*?## "}; { \
printf "  \033[36m%-35s\033[0m %s\n", $$1, $$2; \
}'; \
			echo ""; \
		fi; \
	done
	@echo "==================================================================="

help-%: ## Show help for a specific target
	@grep -hE '^$*:.*?## .*$$' \
		$$(find . -type f \( -name "*.Makefile" -o -name "*.makefile" \) \
			-not -path "*/\.*" 2>/dev/null) \
		$(MAKEFILE_LIST) 2>/dev/null | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-35s\033[0m %s\n", $$1, $$2}'

# ─── Standards compliance ─────────────────────────────────────────────────────

install: ## No install step — containers are standalone
	@echo "No install step needed — run 'docker compose up' directly"

install-dev: ## No dev install step — the commit gate is host-native (uv tool install pre-commit)
	@echo "No dev install step — install the host gate once with 'uv tool install pre-commit'"

UV_IMAGE ?= ghcr.io/astral-sh/uv:0.13.15-python3.14-trixie-slim@sha256:7e6ab7c586d3c3f04c87402afbd6ff91173fc7b127f4ee76e89c57e95a7cfca6
UV_LOCKED_SERVICES ?= django-drf flask flask-db-migrations pytest python-dev
UV_DOCKER = docker run --rm -u "$$(id -u):$$(id -g)" -e UV_CACHE_DIR=/tmp/uv-cache -e UV_PYTHON_DOWNLOADS=never

uv-lock: ## Regenerate <service>/uv.lock (SERVICE=pytest, default: all locked images)
	@for s in $(or $(SERVICE),$(UV_LOCKED_SERVICES)); do \
		$(UV_DOCKER) -v "$(CURDIR)/$$s:/work" -w /work $(UV_IMAGE) uv lock || exit 1; \
	done

lock-check: ## Fail if a locked image's uv.lock is out of date with its pyproject.toml
	@for s in $(UV_LOCKED_SERVICES); do \
		$(UV_DOCKER) -v "$(CURDIR)/$$s:/work:ro" -w /work $(UV_IMAGE) uv lock --check || exit 1; \
	done

dev: ## Start all containers in development mode
	docker compose up

test: ## Validate docker-compose configuration
	docker compose config --quiet && echo "docker-compose config OK"

test-cov: ## Alias → test (no coverage for container definitions)
	$(MAKE) test

lint: ## Lint Dockerfiles via pre-commit
	pre-commit run --all-files

format: ## Format files via pre-commit
	pre-commit run --all-files prettier 2>/dev/null || pre-commit run --all-files

format-check: ## Check formatting/lint without writing (report drift)
	pre-commit run --all-files

typecheck: ## Validate Dockerfiles syntax (alias → test)
	$(MAKE) test

clean: ## Remove containers and volumes
	docker compose down -v --remove-orphans

ci: ## Run the full local gate (lint + config validation)
	$(MAKE) lint
	$(MAKE) test
