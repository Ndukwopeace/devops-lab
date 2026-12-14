.PHONY: validate test build up down logs status

validate:
	docker compose config -q

test:
	./scripts/ci/test-all.sh

build:
	docker compose build

up:
	docker compose up -d --build

down:
	docker compose down

logs:
	docker compose logs -n 100

status:
	docker compose ps


.PHONY: integration

integration:
	./scripts/ci/test-integration.sh