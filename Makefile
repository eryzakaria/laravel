.PHONY: up down build install key migrate seed fresh logs

# Start containers
up:
	docker compose up -d

# Stop containers
down:
	docker compose down

# Rebuild containers
build:
	docker compose build --no-cache

# Docker commands
push:
	@echo "Push Docker image..."
	docker push dsdevopsengineer/private-cas:latest

# Install dependencies via composer
install:
	docker compose exec app composer install

# Generate Laravel app key
key:
	docker compose exec app ./artisan key:generate --ansi

# Run migrations
migrate:
	docker compose exec app ./artisan migrate

# Fresh migrate + seed
fresh:
	docker compose exec app ./artisan migrate:fresh --seed

# Seed database only
seed:
	docker compose exec app ./artisan db:seed

# Tail app logs
logs:
	docker compose logs -f app
