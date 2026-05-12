# Variables
DOCKER_REGISTRY=langgenius
WEB_IMAGE=$(DOCKER_REGISTRY)/dify-web
API_IMAGE=$(DOCKER_REGISTRY)/dify-api
VERSION=latest
DOCKER_COMPOSE_FILE=docker-compose.middleware.yaml
DOCKER_ENV_FILE=middleware.env
DOCKER_PROJECT=dify

# Default target - show help
.DEFAULT_GOAL := help

# Backend Development Environment Setup
.PHONY: dev-setup prepare-docker prepare-web prepare-api

# Runtime Startup Targets
.PHONY: start-web start-web-bg start-web-fg start-api start-api-bg start-api-fg start-docker start-all start-all-bg start-all-fg stop-web stop-api stop-docker stop-all logs-web logs-api status kill-port-%

kill-port-%:
	@PIDS=$$(ss -ltnp "( sport = :$* )" 2>/dev/null | grep -o 'pid=[0-9]\+' | cut -d= -f2 | sort -u); \
	if [ -n "$$PIDS" ]; then \
		echo "🛑 Killing processes on port $*: $$PIDS"; \
		kill $$PIDS 2>/dev/null || true; \
		sleep 1; \
		PIDS=$$(ss -ltnp "( sport = :$* )" 2>/dev/null | grep -o 'pid=[0-9]\+' | cut -d= -f2 | sort -u); \
		if [ -n "$$PIDS" ]; then \
			echo "⚠️ Force killing processes on port $*: $$PIDS"; \
			kill -9 $$PIDS 2>/dev/null || true; \
		fi; \
	else \
		echo "ℹ️ No process is listening on port $*"; \
	fi

start-web: start-web-bg

start-web-fg: kill-port-3000
	@echo "🚀 Starting web..."
	@pnpm install && WATCHPACK_POLLING=$${WATCHPACK_POLLING:-true} CHOKIDAR_USEPOLLING=$${CHOKIDAR_USEPOLLING:-1} pnpm --dir web dev --webpack

start-web-bg: kill-port-3000
	@echo "🚀 Starting web in background..."
	@nohup sh -c 'pnpm install && WATCHPACK_POLLING=$${WATCHPACK_POLLING:-true} CHOKIDAR_USEPOLLING=$${CHOKIDAR_USEPOLLING:-1} pnpm --dir web dev --webpack' > /tmp/dify-start-web.log 2>&1 &
	@echo "📝 Web logs: /tmp/dify-start-web.log"

start-api: start-api-bg

start-api-fg: kill-port-5001
	@echo "🚀 Starting api..."
	@cd api && uv run flask db upgrade
	@cd api && uv run flask run --host 0.0.0.0 --port=5001 --debug

start-api-bg: kill-port-5001
	@echo "🚀 Starting api in background..."
	@nohup sh -c 'cd api && uv run flask db upgrade && uv run flask run --host 0.0.0.0 --port=5001 --debug' > /tmp/dify-start-api.log 2>&1 &
	@echo "📝 API logs: /tmp/dify-start-api.log"

start-docker:
	@echo "🚀 Restarting docker middleware..."
	@cd docker && docker compose --env-file $(DOCKER_ENV_FILE) -f $(DOCKER_COMPOSE_FILE) -p $(DOCKER_PROJECT) down --remove-orphans || true
	@cd docker && docker compose --env-file $(DOCKER_ENV_FILE) -f $(DOCKER_COMPOSE_FILE) -p $(DOCKER_PROJECT) up -d

start-all: start-all-bg

start-all-fg: start-docker
	@echo "🚀 Starting api in background..."
	@$(MAKE) start-api-bg
	@echo "📝 API logs: /tmp/dify-start-api.log"
	@echo "🚀 Starting web in foreground..."
	@$(MAKE) start-web-fg

start-all-bg: start-docker
	@$(MAKE) start-api-bg
	@$(MAKE) start-web-bg
	@echo "✅ All services started in background"

stop-web: kill-port-3000
	@echo "✅ Web stopped"

stop-api: kill-port-5001
	@echo "✅ API stopped"

stop-docker:
	@echo "🛑 Stopping docker middleware..."
	@cd docker && docker compose --env-file $(DOCKER_ENV_FILE) -f $(DOCKER_COMPOSE_FILE) -p $(DOCKER_PROJECT) down

stop-all: stop-web stop-api stop-docker
	@echo "✅ All services stopped"

logs-web:
	@echo "📄 Tailing web logs: /tmp/dify-start-web.log"
	@tail -n 200 -f /tmp/dify-start-web.log

logs-api:
	@echo "📄 Tailing api logs: /tmp/dify-start-api.log"
	@tail -n 200 -f /tmp/dify-start-api.log

status:
	@echo "📊 Service status"
	@echo "--- web (3000) ---"
	@ss -ltnp "( sport = :3000 )" 2>/dev/null || true
	@echo "--- api (5001) ---"
	@ss -ltnp "( sport = :5001 )" 2>/dev/null || true
	@echo "--- docker project: $(DOCKER_PROJECT) ---"
	@cd docker && docker compose --env-file $(DOCKER_ENV_FILE) -f $(DOCKER_COMPOSE_FILE) -p $(DOCKER_PROJECT) ps || true

# Dev setup target
dev-setup: prepare-docker prepare-web prepare-api
	@echo "✅ Backend development environment setup complete!"

# Step 1: Prepare Docker middleware
prepare-docker:
	@echo "🐳 Setting up Docker middleware..."
	@cp -n docker/middleware.env.example docker/middleware.env 2>/dev/null || echo "Docker middleware.env already exists"
	@cd docker && docker compose -f docker-compose.middleware.yaml --env-file middleware.env -p dify-middlewares-dev up -d
	@echo "✅ Docker middleware started"

# Step 2: Prepare web environment
prepare-web:
	@echo "🌐 Setting up web environment..."
	@cp -n web/.env.example web/.env.local 2>/dev/null || echo "Web .env.local already exists"
	@pnpm install
	@echo "✅ Web environment prepared (not started)"

# Step 3: Prepare API environment
prepare-api:
	@echo "🔧 Setting up API environment..."
	@cp -n api/.env.example api/.env 2>/dev/null || echo "API .env already exists"
	@cd api && uv sync --dev
	@cd api && uv run flask db upgrade
	@echo "✅ API environment prepared (not started)"

# Clean dev environment
dev-clean:
	@echo "⚠️  Stopping Docker containers..."
	@cd docker && docker compose -f docker-compose.middleware.yaml --env-file middleware.env -p dify-middlewares-dev down
	@echo "🗑️  Removing volumes..."
	@rm -rf docker/volumes/db
	@rm -rf docker/volumes/redis
	@rm -rf docker/volumes/plugin_daemon
	@rm -rf docker/volumes/weaviate
	@rm -rf api/storage
	@echo "✅ Cleanup complete"

# Backend Code Quality Commands
format:
	@echo "🎨 Running ruff format..."
	@uv run --project api --dev ruff format ./api
	@echo "✅ Code formatting complete"

check:
	@echo "🔍 Running ruff check..."
	@uv run --project api --dev ruff check ./api
	@echo "✅ Code check complete"

lint:
	@echo "🔧 Running ruff format, check with fixes, import linter, and dotenv-linter..."
	@uv run --project api --dev ruff format ./api
	@uv run --project api --dev ruff check --fix ./api
	@uv run --directory api --dev lint-imports
	@uv run --project api --dev dotenv-linter ./api/.env.example ./web/.env.example
	@echo "✅ Linting complete"

type-check:
	@echo "📝 Running type checks (basedpyright + pyrefly + mypy)..."
	@./dev/basedpyright-check $(PATH_TO_CHECK)
	@./dev/pyrefly-check-local
	@uv --directory api run mypy --exclude-gitignore --exclude 'tests/' --exclude 'migrations/' --check-untyped-defs --disable-error-code=import-untyped .
	@echo "✅ Type checks complete"

type-check-core:
	@echo "📝 Running core type checks (basedpyright + mypy)..."
	@./dev/basedpyright-check $(PATH_TO_CHECK)
	@uv --directory api run mypy --exclude-gitignore --exclude 'tests/' --exclude 'migrations/' --check-untyped-defs --disable-error-code=import-untyped .
	@echo "✅ Core type checks complete"

test:
	@echo "🧪 Running backend unit tests..."
	@if [ -n "$(TARGET_TESTS)" ]; then \
		echo "Target: $(TARGET_TESTS)"; \
		uv run --project api --dev pytest $(TARGET_TESTS); \
	else \
		PYTEST_XDIST_ARGS="-n auto" uv run --project api --dev dev/pytest/pytest_unit_tests.sh; \
	fi
	@echo "✅ Tests complete"

# Build Docker images
build-web:
	@echo "Building web Docker image: $(WEB_IMAGE):$(VERSION)..."
	docker build -f web/Dockerfile -t $(WEB_IMAGE):$(VERSION) .
	@echo "Web Docker image built successfully: $(WEB_IMAGE):$(VERSION)"

build-api:
	@echo "Building API Docker image: $(API_IMAGE):$(VERSION)..."
	docker build -t $(API_IMAGE):$(VERSION) ./api
	@echo "API Docker image built successfully: $(API_IMAGE):$(VERSION)"

# Push Docker images
push-web:
	@echo "Pushing web Docker image: $(WEB_IMAGE):$(VERSION)..."
	docker push $(WEB_IMAGE):$(VERSION)
	@echo "Web Docker image pushed successfully: $(WEB_IMAGE):$(VERSION)"

push-api:
	@echo "Pushing API Docker image: $(API_IMAGE):$(VERSION)..."
	docker push $(API_IMAGE):$(VERSION)
	@echo "API Docker image pushed successfully: $(API_IMAGE):$(VERSION)"

# Build all images
build-all: build-web build-api

# Push all images
push-all: push-web push-api

build-push-api: build-api push-api
build-push-web: build-web push-web

# Build and push all images
build-push-all: build-all push-all
	@echo "All Docker images have been built and pushed."

# Help target
help:
	@echo "Development Setup Targets:"
	@echo "  make dev-setup      - Run all setup steps for backend dev environment"
	@echo "  make prepare-docker - Set up Docker middleware"
	@echo "  make prepare-web    - Set up web environment"
	@echo "  make prepare-api    - Set up API environment"
	@echo "  make dev-clean      - Stop Docker middleware containers"
	@echo ""
	@echo "Run Targets:"
	@echo "  make start-docker   - Restart docker middleware"
	@echo "  make start-api      - Kill old process on 5001 and start api in background"
	@echo "  make start-api-fg   - Kill old process on 5001 and start api in foreground"
	@echo "  make start-api-bg   - Kill old process on 5001 and start api in background"
	@echo "  make start-web      - Kill old process on 3000 and start web in background"
	@echo "  make start-web-fg   - Kill old process on 3000 and start web in foreground"
	@echo "  make start-web-bg   - Kill old process on 3000 and start web in background"
	@echo "  make start-all      - Start docker + api(background) + web(background)"
	@echo "  make start-all-fg   - Start docker + api(background) + web(foreground)"
	@echo "  make start-all-bg   - Start docker + api(background) + web(background)"
	@echo "  make stop-docker    - Stop docker middleware"
	@echo "  make stop-api       - Stop api process on 5001"
	@echo "  make stop-web       - Stop web process on 3000"
	@echo "  make stop-all       - Stop web + api + docker middleware"
	@echo "  make logs-web       - Tail web logs from /tmp/dify-start-web.log"
	@echo "  make logs-api       - Tail api logs from /tmp/dify-start-api.log"
	@echo "  make status         - Show web/api port and docker status"
	@echo ""
	@echo "Backend Code Quality:"
	@echo "  make format         - Format code with ruff"
	@echo "  make check          - Check code with ruff"
	@echo "  make lint           - Format, fix, and lint code (ruff, imports, dotenv)"
	@echo "  make type-check     - Run type checks (basedpyright, pyrefly, mypy)"
	@echo "  make type-check-core - Run core type checks (basedpyright, mypy)"
	@echo "  make test           - Run backend unit tests (or TARGET_TESTS=./api/tests/<target_tests>)"
	@echo ""
	@echo "Docker Build Targets:"
	@echo "  make build-web      - Build web Docker image"
	@echo "  make build-api      - Build API Docker image"
	@echo "  make build-all      - Build all Docker images"
	@echo "  make push-all       - Push all Docker images"
	@echo "  make build-push-all - Build and push all Docker images"

# Phony targets
.PHONY: build-web build-api push-web push-api build-all push-all build-push-all dev-setup prepare-docker prepare-web prepare-api dev-clean help format check lint type-check test
