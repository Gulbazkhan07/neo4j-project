// List sample patient journeys
MATCH (p:Patient)-[:HAD_ENCOUNTER]->(e:Encounter)-[:TREATED_BY]->(pr:Provider)
OPTIONAL MATCH (e)-[:AT_FACILITY]->(f:Facility)
RETURN p.patient_id,
       p.full_name,
       e.encounter_id,
       e.encounter_date,
       e.diagnosis_code,
       pr.full_name AS provider,
       f.name AS facility
ORDER BY e.encounter_date DESC
LIMIT 25;
