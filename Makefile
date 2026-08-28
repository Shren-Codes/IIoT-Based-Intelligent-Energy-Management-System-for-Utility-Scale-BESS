# BESS EMS – Developer Makefile
SHELL := /bin/bash

.PHONY: help start stop logs migrate seed test lint build clean

help:
	@echo "BESS EMS – Available targets:"
	@echo "  make start      Start all services"
	@echo "  make stop       Stop all services"
	@echo "  make logs       Follow all service logs"
	@echo "  make migrate    Run database migrations"
	@echo "  make seed       Seed initial data"
	@echo "  make test       Run full test suite"
	@echo "  make lint       Run ruff + mypy"
	@echo "  make build      Build all Docker images"
	@echo "  make clean      Remove volumes and containers"

start:
	cp -n .env.example .env || true
	docker compose up -d --build

stop:
	docker compose down

logs:
	docker compose logs -f --tail=100

migrate:
	docker compose run --rm db-migrations alembic upgrade head

seed:
	docker compose exec svc-auth python -m scripts.seed_data

test:
	docker compose run --rm svc-auth pytest tests/ -v --tb=short
	docker compose run --rm svc-identity pytest tests/ -v --tb=short
	docker compose run --rm svc-asset-management pytest tests/ -v --tb=short

lint:
	ruff check cloud/ shared/
	mypy cloud/ shared/ --ignore-missing-imports

build:
	docker compose build --parallel

clean:
	docker compose down -v --remove-orphans
