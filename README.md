# Neo4j Healthcare Graph Sandbox

Docker-first Neo4j project for healthcare graph modeling with built-in synthetic test data generation.

## What this repo showcases
- Reproducible local environment with `docker compose`
- Versioned Cypher migrations for schema + seed
- CSV-based data import mounted into Neo4j import directory
- In-repo synthetic healthcare, fulfillment, and digital attribution data generation
- Smoke test queries for quick validation

## Repository Structure
```text
.
├── compose.yaml
├── docker/
│   └── neo4j/
│       ├── Dockerfile
│       └── entrypoint.sh
├── cypher/
│   ├── migrations/
│   │   ├── 001_constraints.cypher
│   │   ├── 100_seed_base.cypher
│   │   └── 110_seed_from_csv.cypher
│   └── queries/
│       ├── healthcare_examples.cypher
│       └── analytics.cypher
├── data/
│   ├── model/
│   │   ├── model.md
│   │   └── schema.png
│   └── sample/
│       ├── patients.csv
│       ├── providers.csv
│       ├── facilities.csv
│       ├── encounters.csv
│       ├── consultations.csv
│       ├── prescriptions.csv
│       ├── pharmacies.csv
│       ├── sales_orders.csv
│       ├── carriers.csv
│       ├── deliveries.csv
│       ├── marketing_campaigns.csv
│       ├── website_sessions.csv
│       └── user_interactions.csv
├── generators/
│   └── synthetic-healthcare/
│       └── src/synthetic_healthcare/generate.py
├── tests/
│   └── smoke/
└── Makefile
```

## Prerequisites
- Docker Desktop (or compatible Docker runtime)
- Python 3.10+ (for local data generation)

## Quickstart
1. Create local env file:

```bash
cp .env.example .env
```

2. (Optional) Generate fresh synthetic CSV files:

```bash
make gen-data
```

3. Build and start Neo4j:

```bash
make up
```

Migrations are auto-applied by the Neo4j container entrypoint.

4. Open Neo4j Browser:
- `http://localhost:7474`

5. Run smoke checks:

```bash
make smoke
```

## Useful Commands

```bash
make ps
make logs
make migrate
make reset
```

## Data generation
Small dataset:

```bash
make gen-data
```

Larger dataset:

```bash
make gen-data-large
```

## Generated sample domains
- Clinical graph: patients, providers, doctors, consultants, nurses, facilities, encounters, consultations
- Medication workflow: prescriptions, pharmacies, sales orders, deliveries, carriers
- Web analytics: marketing campaigns, website sessions, GA4-style raw user interactions

## Notes
- `runtime/` is intentionally ignored and holds Neo4j runtime data/logs.
- Keep `.env` local; use `.env.example` as the committed template.
- CSV files in `data/sample/` are mounted into Neo4j as `file:///...` imports.
