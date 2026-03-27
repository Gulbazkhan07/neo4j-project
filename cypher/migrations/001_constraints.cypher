// Healthcare graph constraints and indexes

CREATE CONSTRAINT patient_id_unique IF NOT EXISTS
FOR (p:Patient)
REQUIRE p.patient_id IS UNIQUE;

CREATE CONSTRAINT provider_id_unique IF NOT EXISTS
FOR (p:Provider)
REQUIRE p.provider_id IS UNIQUE;

CREATE CONSTRAINT facility_id_unique IF NOT EXISTS
FOR (f:Facility)
REQUIRE f.facility_id IS UNIQUE;

CREATE CONSTRAINT encounter_id_unique IF NOT EXISTS
FOR (e:Encounter)
REQUIRE e.encounter_id IS UNIQUE;

CREATE CONSTRAINT consultation_id_unique IF NOT EXISTS
FOR (c:Consultation)
REQUIRE c.consultation_id IS UNIQUE;

CREATE CONSTRAINT prescription_id_unique IF NOT EXISTS
FOR (rx:Prescription)
REQUIRE rx.prescription_id IS UNIQUE;

CREATE CONSTRAINT pharmacy_id_unique IF NOT EXISTS
FOR (p:Pharmacy)
REQUIRE p.pharmacy_id IS UNIQUE;

CREATE CONSTRAINT sales_order_id_unique IF NOT EXISTS
FOR (so:SalesOrder)
REQUIRE so.sales_order_id IS UNIQUE;

CREATE CONSTRAINT delivery_id_unique IF NOT EXISTS
FOR (d:Delivery)
REQUIRE d.delivery_id IS UNIQUE;

CREATE CONSTRAINT carrier_id_unique IF NOT EXISTS
FOR (c:Carrier)
REQUIRE c.carrier_id IS UNIQUE;

CREATE CONSTRAINT campaign_id_unique IF NOT EXISTS
FOR (mc:MarketingCampaign)
REQUIRE mc.campaign_id IS UNIQUE;

CREATE CONSTRAINT session_id_unique IF NOT EXISTS
FOR (s:WebSession)
REQUIRE s.session_id IS UNIQUE;

CREATE CONSTRAINT user_interaction_id_unique IF NOT EXISTS
FOR (e:UserInteraction)
REQUIRE e.event_id IS UNIQUE;

CREATE INDEX encounter_date_idx IF NOT EXISTS
FOR (e:Encounter)
ON (e.encounter_date);

CREATE INDEX encounter_diagnosis_idx IF NOT EXISTS
FOR (e:Encounter)
ON (e.diagnosis_code);

CREATE INDEX consultation_datetime_idx IF NOT EXISTS
FOR (c:Consultation)
ON (c.consultation_datetime);

CREATE INDEX prescription_status_idx IF NOT EXISTS
FOR (rx:Prescription)
ON (rx.status);

CREATE INDEX sales_order_datetime_idx IF NOT EXISTS
FOR (so:SalesOrder)
ON (so.order_datetime);

CREATE INDEX delivery_status_idx IF NOT EXISTS
FOR (d:Delivery)
ON (d.delivery_status);

CREATE INDEX session_start_idx IF NOT EXISTS
FOR (s:WebSession)
ON (s.session_start);

CREATE INDEX session_source_medium_idx IF NOT EXISTS
FOR (s:WebSession)
ON (s.traffic_source, s.traffic_medium);

CREATE INDEX user_interaction_timestamp_idx IF NOT EXISTS
FOR (e:UserInteraction)
ON (e.event_timestamp);
