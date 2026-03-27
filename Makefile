SHELL := /bin/bash

COMPOSE := docker compose

.PHONY: up down reset logs ps migrate seed shell gen-data gen-data-large smoke

up:
	$(COMPOSE) up -d --build

down:
	$(COMPOSE) down

reset:
	$(COMPOSE) down -v
	rm -rf runtime/data runtime/logs

logs:
	$(COMPOSE) logs -f neo4j

ps:
	$(COMPOSE) ps

migrate:
	$(COMPOSE) exec -T neo4j bash -lc 'password=$${NEO4J_AUTH#*/}; for f in $$(find /workspace/cypher/migrations -maxdepth 1 -type f -name "*.cypher" | sort); do echo "Applying $$f"; cypher-shell -u neo4j -p "$$password" -f "$$f"; done'

seed:
	$(COMPOSE) exec -T neo4j bash -lc 'password=$${NEO4J_AUTH#*/}; cypher-shell -u neo4j -p "$$password" -f /workspace/cypher/migrations/100_seed_base.cypher'

shell:
	$(COMPOSE) exec neo4j bash

gen-data:
	cd generators/synthetic-healthcare && PYTHONPATH=src python3 -m synthetic_healthcare.generate --patients 100 --encounters 300 --seed 42 --out ../../data/sample

gen-data-large:
	cd generators/synthetic-healthcare && PYTHONPATH=src python3 -m synthetic_healthcare.generate --patients 5000 --encounters 20000 --seed 42 --out ../../data/sample

smoke:
	$(COMPOSE) exec -T neo4j bash -lc 'password=$${NEO4J_AUTH#*/}; cypher-shell -u neo4j -p "$$password" -f /workspace/tests/smoke/verify_constraints.cypher; cypher-shell -u neo4j -p "$$password" -f /workspace/tests/smoke/verify_seed.cypher'
