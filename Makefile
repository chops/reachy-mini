# Reachy Mini MuJoCo Simulation - Docker Management
# Convenient commands for building and running Docker containers

.PHONY: help docker-build-vnc docker-build-headless docker-run-vnc docker-run-vnc-detached docker-run-headless docker-stop docker-clean docker-logs docker-test

# Default target
.DEFAULT_GOAL := help

help: ## Show this help message
	@echo "Reachy Mini Docker Commands:"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-25s\033[0m %s\n", $$1, $$2}'
	@echo ""
	@echo "Quick start:"
	@echo "  make docker-build-vnc    # Build VNC image (first time)"
	@echo "  make docker-run-vnc      # Run with 3D viewer"
	@echo ""

docker-build-vnc: ## Build VNC-enabled Docker image
	@echo "🔨 Building VNC Docker image..."
	docker-compose --profile vnc build
	@echo "✅ Build complete! Run 'make docker-run-vnc' to start."

docker-build-headless: ## Build headless Docker image (no 3D viewer)
	@echo "🔨 Building headless Docker image..."
	docker-compose --profile headless build
	@echo "✅ Build complete! Run 'make docker-run-headless' to start."

docker-run-vnc: ## Run VNC simulation (foreground with logs)
	@echo "🚀 Starting Reachy Mini with VNC..."
	@echo ""
	@echo "Access points:"
	@echo "  🌐 3D Viewer: http://localhost:6080"
	@echo "  🎛️  Dashboard: http://localhost:8000"
	@echo ""
	docker-compose --profile vnc up

docker-run-vnc-detached: ## Run VNC simulation in background
	@echo "🚀 Starting Reachy Mini with VNC (background)..."
	docker-compose --profile vnc up -d
	@echo ""
	@echo "✅ Simulation running in background!"
	@echo ""
	@echo "Access points:"
	@echo "  🌐 3D Viewer: http://localhost:6080"
	@echo "  🎛️  Dashboard: http://localhost:8000"
	@echo ""
	@echo "View logs with: make docker-logs"
	@echo "Stop with: make docker-stop"

docker-run-headless: ## Run headless simulation (no 3D viewer)
	@echo "🚀 Starting Reachy Mini (headless mode)..."
	@echo ""
	@echo "Access points:"
	@echo "  🎛️  Dashboard: http://localhost:8000"
	@echo "  📚 API Docs: http://localhost:8000/docs"
	@echo ""
	docker-compose --profile headless up

docker-stop: ## Stop all running containers
	@echo "🛑 Stopping Reachy Mini containers..."
	docker-compose down
	@echo "✅ Stopped."

docker-clean: ## Stop containers and remove images
	@echo "🧹 Cleaning up Docker resources..."
	docker-compose down -v --rmi all
	@echo "✅ Cleanup complete."

docker-logs: ## View container logs
	docker-compose logs -f

docker-test: ## Test if simulation is responding
	@echo "🧪 Testing simulation health..."
	@curl -s http://localhost:8000/api/state/full > /dev/null && \
		echo "✅ Simulation is running and responding!" || \
		echo "❌ Simulation not responding. Is it running?"

docker-shell: ## Open shell in running VNC container
	docker exec -it reachy-mini-vnc /bin/bash

docker-rebuild: ## Rebuild and restart VNC container
	@echo "🔄 Rebuilding and restarting..."
	docker-compose --profile vnc up --build

# Git LFS shortcuts
git-lfs-install: ## Install Git LFS hooks
	git lfs install

git-lfs-pull: ## Pull Git LFS files (model assets)
	git lfs pull

# Full setup from scratch
setup: git-lfs-install git-lfs-pull docker-build-vnc ## Complete first-time setup
	@echo ""
	@echo "✨ Setup complete!"
	@echo ""
	@echo "Run 'make docker-run-vnc' to start the simulation."
	@echo ""
