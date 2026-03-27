// Encounter counts by diagnosis code
MATCH (:Patient)-[:HAD_ENCOUNTER]->(e:Encounter)
RETURN e.diagnosis_code AS diagnosis_code,
       count(*) AS encounter_count
ORDER BY encounter_count DESC, diagnosis_code ASC;

// Top campaigns by consultations attributed through website sessions
MATCH (:Patient)-[:HAS_WEB_SESSION]->(:WebSession)-[:ATTRIBUTED_TO]->(mc:MarketingCampaign)
MATCH (:Patient)-[:ATTENDED_CONSULTATION]->(c:Consultation)
RETURN mc.source,
       mc.medium,
       mc.campaign_name,
       count(DISTINCT c) AS consultations
ORDER BY consultations DESC, mc.campaign_name ASC;

// Conversion funnel from sessions to orders
MATCH (s:WebSession)
OPTIONAL MATCH (s)-[:HAS_EVENT]->(e:UserInteraction {event_name: 'book_consultation'})
OPTIONAL MATCH (s)-[:HAS_EVENT]->(p:UserInteraction {event_name: 'purchase'})
RETURN count(DISTINCT s) AS sessions,
       count(DISTINCT e) AS consultation_bookings,
       count(DISTINCT p) AS purchases;

// Delivery performance by carrier and pharmacy
MATCH (ph:Pharmacy)-[:FULFILLS_ORDER]->(:SalesOrder)-[:SHIPPED_AS]->(d:Delivery)-[:HANDLED_BY]->(c:Carrier)
RETURN ph.name AS pharmacy,
       c.name AS carrier,
       count(d) AS deliveries,
       avg(duration.between(d.shipped_at, d.delivered_at).hours) AS avg_delivery_hours
ORDER BY deliveries DESC, avg_delivery_hours ASC;
