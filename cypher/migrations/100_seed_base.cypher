// Minimal deterministic starter data for graph sanity

MERGE (p1:Patient {patient_id: "P-0001"})
  SET p1.full_name = "Ada Lovelace", p1.sex = "F", p1.dob = date("1990-01-15");
MERGE (p2:Patient {patient_id: "P-0002"})
  SET p2.full_name = "Alan Turing", p2.sex = "M", p2.dob = date("1988-06-23");

MERGE (pr1:Provider {provider_id: "PR-1001"})
  SET pr1.full_name = "Dr. Grace Hopper", pr1.specialty = "Cardiology";

MERGE (f1:Facility {facility_id: "F-01"})
  SET f1.name = "Melbourne Central Hospital", f1.city = "Melbourne";

MERGE (e1:Encounter {encounter_id: "E-100001"})
  SET e1.encounter_date = date("2026-01-12"),
      e1.encounter_type = "outpatient",
      e1.diagnosis_code = "I10";
MERGE (p1)-[:HAD_ENCOUNTER]->(e1)
MERGE (e1)-[:TREATED_BY]->(pr1)
MERGE (e1)-[:AT_FACILITY]->(f1);
