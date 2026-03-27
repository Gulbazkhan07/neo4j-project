# Synthetic Healthcare Data Generator

Generates deterministic CSV test data for Neo4j imports.

## Usage

```bash
PYTHONPATH=src python3 -m synthetic_healthcare.generate \
  --patients 100 \
  --encounters 300 \
  --seed 42 \
  --out ../../data/sample
```

## Files generated
- `patients.csv`
- `providers.csv`
- `facilities.csv`
- `encounters.csv`
- `consultations.csv`
- `prescriptions.csv`
- `pharmacies.csv`
- `sales_orders.csv`
- `carriers.csv`
- `deliveries.csv`
- `marketing_campaigns.csv`
- `website_sessions.csv`
- `user_interactions.csv`

## Dataset themes
- Core healthcare entities: patients, providers, facilities, encounters, consultations
- Medication workflow: prescriptions, pharmacies, sales orders, deliveries, carriers
- Marketing attribution and clickstream: campaigns, sessions, GA4-style event rows
