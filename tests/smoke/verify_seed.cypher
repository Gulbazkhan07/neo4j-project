// Verify the clinical path still exists
MATCH (:Patient)-[:HAD_ENCOUNTER]->(:Encounter)-[:TREATED_BY]->(:Provider)
RETURN count(*) AS encounter_chains;

// Verify prescriptions can be fulfilled into deliveries
MATCH (:Patient)-[:HAS_PRESCRIPTION]->(:Prescription)-[:FULFILLED_BY_ORDER]->(:SalesOrder)-[:SHIPPED_AS]->(:Delivery)
RETURN count(*) AS fulfillment_chains;

// Verify website sessions and attribution are connected
MATCH (:Patient)-[:HAS_WEB_SESSION]->(:WebSession)-[:ATTRIBUTED_TO]->(:MarketingCampaign)
RETURN count(*) AS attributed_sessions;
