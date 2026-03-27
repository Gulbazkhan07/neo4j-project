// Verify core labels exist after migrations/seed
MATCH (p:Patient)
WITH count(p) AS patients
MATCH (e:Encounter)
WITH patients, count(e) AS encounters
RETURN patients, encounters;
