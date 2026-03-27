// Bulk import from CSV files mounted at /var/lib/neo4j/import
// Expected files:
// patients.csv, providers.csv, facilities.csv, encounters.csv, consultations.csv,
// prescriptions.csv, pharmacies.csv, sales_orders.csv, carriers.csv, deliveries.csv,
// marketing_campaigns.csv, website_sessions.csv, user_interactions.csv

LOAD CSV WITH HEADERS FROM 'file:///patients.csv' AS row
WITH row WHERE row.patient_id IS NOT NULL AND row.patient_id <> ''
MERGE (p:Patient {patient_id: row.patient_id})
SET p.full_name = row.full_name,
    p.sex = row.sex,
    p.dob = date(row.dob),
    p.email = row.email,
    p.phone = row.phone,
    p.city = row.city,
    p.state = row.state,
    p.postal_code = row.postal_code;

LOAD CSV WITH HEADERS FROM 'file:///facilities.csv' AS row
WITH row WHERE row.facility_id IS NOT NULL AND row.facility_id <> ''
MERGE (f:Facility {facility_id: row.facility_id})
SET f.name = row.name,
    f.city = row.city,
    f.state = row.state;

LOAD CSV WITH HEADERS FROM 'file:///providers.csv' AS row
WITH row WHERE row.provider_id IS NOT NULL AND row.provider_id <> ''
MERGE (p:Provider {provider_id: row.provider_id})
SET p.full_name = row.full_name,
    p.specialty = row.specialty,
    p.provider_role = row.provider_role
WITH p, row
FOREACH (_ IN CASE WHEN row.provider_role = 'doctor' THEN [1] ELSE [] END | SET p:Doctor)
FOREACH (_ IN CASE WHEN row.provider_role = 'consultant' THEN [1] ELSE [] END | SET p:Consultant)
FOREACH (_ IN CASE WHEN row.provider_role = 'nurse' THEN [1] ELSE [] END | SET p:Nurse)
WITH p, row
MATCH (f:Facility {facility_id: row.facility_id})
MERGE (p)-[:PRIMARY_FACILITY]->(f);

LOAD CSV WITH HEADERS FROM 'file:///encounters.csv' AS row
WITH row WHERE row.encounter_id IS NOT NULL AND row.encounter_id <> ''
MERGE (e:Encounter {encounter_id: row.encounter_id})
SET e.encounter_date = date(row.encounter_date),
    e.encounter_type = row.encounter_type,
    e.diagnosis_code = row.diagnosis_code
WITH e, row
MATCH (p:Patient {patient_id: row.patient_id})
MATCH (pr:Provider {provider_id: row.provider_id})
MATCH (f:Facility {facility_id: row.facility_id})
MERGE (p)-[:HAD_ENCOUNTER]->(e)
MERGE (e)-[:TREATED_BY]->(pr)
MERGE (e)-[:AT_FACILITY]->(f);

LOAD CSV WITH HEADERS FROM 'file:///consultations.csv' AS row
WITH row WHERE row.consultation_id IS NOT NULL AND row.consultation_id <> ''
MERGE (c:Consultation {consultation_id: row.consultation_id})
SET c.consultation_datetime = datetime(row.consultation_datetime),
    c.consultation_mode = row.consultation_mode,
    c.chief_complaint = row.chief_complaint,
    c.status = row.status
WITH c, row
MATCH (p:Patient {patient_id: row.patient_id})
MATCH (pr:Provider {provider_id: row.provider_id})
MATCH (f:Facility {facility_id: row.facility_id})
MATCH (e:Encounter {encounter_id: row.encounter_id})
MERGE (p)-[:ATTENDED_CONSULTATION]->(c)
MERGE (c)-[:WITH_PROVIDER]->(pr)
MERGE (c)-[:AT_FACILITY]->(f)
MERGE (c)-[:RELATED_TO_ENCOUNTER]->(e);

LOAD CSV WITH HEADERS FROM 'file:///pharmacies.csv' AS row
WITH row WHERE row.pharmacy_id IS NOT NULL AND row.pharmacy_id <> ''
MERGE (p:Pharmacy {pharmacy_id: row.pharmacy_id})
SET p.name = row.name,
    p.city = row.city,
    p.state = row.state,
    p.postal_code = row.postal_code,
    p.pharmacy_type = row.pharmacy_type;

LOAD CSV WITH HEADERS FROM 'file:///prescriptions.csv' AS row
WITH row WHERE row.prescription_id IS NOT NULL AND row.prescription_id <> ''
MERGE (rx:Prescription {prescription_id: row.prescription_id})
SET rx.medication_name = row.medication_name,
    rx.dosage = row.dosage,
    rx.quantity = toInteger(row.quantity),
    rx.refills = toInteger(row.refills),
    rx.issued_date = date(row.issued_date),
    rx.status = row.status
WITH rx, row
MATCH (c:Consultation {consultation_id: row.consultation_id})
MATCH (p:Patient {patient_id: row.patient_id})
MATCH (pr:Provider {provider_id: row.provider_id})
MATCH (ph:Pharmacy {pharmacy_id: row.pharmacy_id})
MERGE (c)-[:RESULTED_IN_PRESCRIPTION]->(rx)
MERGE (p)-[:HAS_PRESCRIPTION]->(rx)
MERGE (pr)-[:ISSUED_PRESCRIPTION]->(rx)
MERGE (ph)-[:DISPENSES]->(rx);

LOAD CSV WITH HEADERS FROM 'file:///carriers.csv' AS row
WITH row WHERE row.carrier_id IS NOT NULL AND row.carrier_id <> ''
MERGE (c:Carrier {carrier_id: row.carrier_id})
SET c.name = row.name,
    c.service_level = row.service_level,
    c.support_phone = row.support_phone;

LOAD CSV WITH HEADERS FROM 'file:///sales_orders.csv' AS row
WITH row WHERE row.sales_order_id IS NOT NULL AND row.sales_order_id <> ''
MERGE (so:SalesOrder {sales_order_id: row.sales_order_id})
SET so.order_datetime = datetime(row.order_datetime),
    so.channel = row.channel,
    so.order_status = row.order_status,
    so.order_total = toFloat(row.order_total),
    so.currency = row.currency
WITH so, row
MATCH (rx:Prescription {prescription_id: row.prescription_id})
MATCH (p:Patient {patient_id: row.patient_id})
MATCH (ph:Pharmacy {pharmacy_id: row.pharmacy_id})
MERGE (rx)-[:FULFILLED_BY_ORDER]->(so)
MERGE (p)-[:PLACED_ORDER]->(so)
MERGE (ph)-[:FULFILLS_ORDER]->(so);

LOAD CSV WITH HEADERS FROM 'file:///deliveries.csv' AS row
WITH row WHERE row.delivery_id IS NOT NULL AND row.delivery_id <> ''
MERGE (d:Delivery {delivery_id: row.delivery_id})
SET d.delivery_service = row.delivery_service,
    d.shipped_at = datetime(row.shipped_at),
    d.delivered_at = datetime(row.delivered_at),
    d.delivery_status = row.delivery_status,
    d.tracking_number = row.tracking_number,
    d.delivery_city = row.delivery_city,
    d.delivery_state = row.delivery_state,
    d.delivery_postal_code = row.delivery_postal_code
WITH d, row
MATCH (so:SalesOrder {sales_order_id: row.sales_order_id})
MATCH (c:Carrier {carrier_id: row.carrier_id})
MATCH (ph:Pharmacy {pharmacy_id: row.pharmacy_id})
MATCH (p:Patient {patient_id: row.patient_id})
MERGE (so)-[:SHIPPED_AS]->(d)
MERGE (d)-[:HANDLED_BY]->(c)
MERGE (d)-[:DISPATCHED_FROM]->(ph)
MERGE (d)-[:DELIVERED_TO]->(p);

LOAD CSV WITH HEADERS FROM 'file:///marketing_campaigns.csv' AS row
WITH row WHERE row.campaign_id IS NOT NULL AND row.campaign_id <> ''
MERGE (mc:MarketingCampaign {campaign_id: row.campaign_id})
SET mc.campaign_name = row.campaign_name,
    mc.source = row.source,
    mc.medium = row.medium,
    mc.ad_platform = row.ad_platform,
    mc.ad_content = row.ad_content,
    mc.landing_path = row.landing_path,
    mc.click_id_type = row.click_id_type;

LOAD CSV WITH HEADERS FROM 'file:///website_sessions.csv' AS row
WITH row WHERE row.session_id IS NOT NULL AND row.session_id <> ''
MERGE (s:WebSession {session_id: row.session_id})
SET s.user_pseudo_id = row.user_pseudo_id,
    s.session_start = datetime(row.session_start),
    s.session_date = date(row.session_date),
    s.device_category = row.device_category,
    s.geo_city = row.geo_city,
    s.geo_state = row.geo_state,
    s.traffic_source = row.traffic_source,
    s.traffic_medium = row.traffic_medium,
    s.traffic_campaign = row.traffic_campaign,
    s.ad_content = row.ad_content,
    s.gclid = CASE WHEN row.gclid = '' THEN NULL ELSE row.gclid END,
    s.fbclid = CASE WHEN row.fbclid = '' THEN NULL ELSE row.fbclid END,
    s.page_referrer = CASE WHEN row.page_referrer = '' THEN NULL ELSE row.page_referrer END,
    s.landing_page = row.landing_page,
    s.engaged_session = toInteger(row.engaged_session)
WITH s, row
MATCH (p:Patient {patient_id: row.patient_id})
MATCH (mc:MarketingCampaign {campaign_id: row.campaign_id})
MERGE (p)-[:HAS_WEB_SESSION]->(s)
MERGE (s)-[:ATTRIBUTED_TO]->(mc);

LOAD CSV WITH HEADERS FROM 'file:///user_interactions.csv' AS row
WITH row WHERE row.event_id IS NOT NULL AND row.event_id <> ''
MERGE (e:UserInteraction {event_id: row.event_id})
SET e.user_pseudo_id = row.user_pseudo_id,
    e.event_timestamp = datetime(row.event_timestamp),
    e.event_name = row.event_name,
    e.event_category = row.event_category,
    e.event_label = row.event_label,
    e.page_location = row.page_location,
    e.page_title = row.page_title,
    e.page_referrer = CASE WHEN row.page_referrer = '' THEN NULL ELSE row.page_referrer END,
    e.event_value = toInteger(row.event_value)
WITH e, row
MATCH (s:WebSession {session_id: row.session_id})
MATCH (p:Patient {patient_id: row.patient_id})
MERGE (s)-[:HAS_EVENT]->(e)
MERGE (p)-[:TRIGGERED_EVENT]->(e)
WITH e, row
OPTIONAL MATCH (c:Consultation {consultation_id: row.consultation_id})
FOREACH (_ IN CASE WHEN c IS NULL THEN [] ELSE [1] END | MERGE (e)-[:RELATED_TO_CONSULTATION]->(c))
WITH e, row
OPTIONAL MATCH (so:SalesOrder {sales_order_id: row.sales_order_id})
FOREACH (_ IN CASE WHEN so IS NULL THEN [] ELSE [1] END | MERGE (e)-[:RELATED_TO_ORDER]->(so));
