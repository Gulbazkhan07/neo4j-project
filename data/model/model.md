# Healthcare Graph Data Model

## Labels
- `Patient`
- `Provider`
- `Doctor`
- `Consultant`
- `Nurse`
- `Facility`
- `Encounter`
- `Consultation`
- `Prescription`
- `Pharmacy`
- `SalesOrder`
- `Delivery`
- `Carrier`
- `MarketingCampaign`
- `WebSession`
- `UserInteraction`

## Relationships
- `(:Patient)-[:HAD_ENCOUNTER]->(:Encounter)`
- `(:Encounter)-[:TREATED_BY]->(:Provider)`
- `(:Encounter)-[:AT_FACILITY]->(:Facility)`
- `(:Provider)-[:PRIMARY_FACILITY]->(:Facility)`
- `(:Patient)-[:ATTENDED_CONSULTATION]->(:Consultation)`
- `(:Consultation)-[:WITH_PROVIDER]->(:Provider)`
- `(:Consultation)-[:AT_FACILITY]->(:Facility)`
- `(:Consultation)-[:RELATED_TO_ENCOUNTER]->(:Encounter)`
- `(:Consultation)-[:RESULTED_IN_PRESCRIPTION]->(:Prescription)`
- `(:Patient)-[:HAS_PRESCRIPTION]->(:Prescription)`
- `(:Provider)-[:ISSUED_PRESCRIPTION]->(:Prescription)`
- `(:Pharmacy)-[:DISPENSES]->(:Prescription)`
- `(:Prescription)-[:FULFILLED_BY_ORDER]->(:SalesOrder)`
- `(:Patient)-[:PLACED_ORDER]->(:SalesOrder)`
- `(:Pharmacy)-[:FULFILLS_ORDER]->(:SalesOrder)`
- `(:SalesOrder)-[:SHIPPED_AS]->(:Delivery)`
- `(:Delivery)-[:HANDLED_BY]->(:Carrier)`
- `(:Delivery)-[:DISPATCHED_FROM]->(:Pharmacy)`
- `(:Delivery)-[:DELIVERED_TO]->(:Patient)`
- `(:Patient)-[:HAS_WEB_SESSION]->(:WebSession)`
- `(:WebSession)-[:ATTRIBUTED_TO]->(:MarketingCampaign)`
- `(:WebSession)-[:HAS_EVENT]->(:UserInteraction)`
- `(:Patient)-[:TRIGGERED_EVENT]->(:UserInteraction)`
- `(:UserInteraction)-[:RELATED_TO_CONSULTATION]->(:Consultation)`
- `(:UserInteraction)-[:RELATED_TO_ORDER]->(:SalesOrder)`

## Node Properties
- `Patient`: `patient_id`, `full_name`, `sex`, `dob`, `email`, `phone`, `city`, `state`, `postal_code`
- `Provider`: `provider_id`, `full_name`, `specialty`, `provider_role`
- `Facility`: `facility_id`, `name`, `city`, `state`
- `Encounter`: `encounter_id`, `encounter_date`, `encounter_type`, `diagnosis_code`
- `Consultation`: `consultation_id`, `consultation_datetime`, `consultation_mode`, `chief_complaint`, `status`
- `Prescription`: `prescription_id`, `medication_name`, `dosage`, `quantity`, `refills`, `issued_date`, `status`
- `Pharmacy`: `pharmacy_id`, `name`, `city`, `state`, `postal_code`, `pharmacy_type`
- `SalesOrder`: `sales_order_id`, `order_datetime`, `channel`, `order_status`, `order_total`, `currency`
- `Delivery`: `delivery_id`, `delivery_service`, `shipped_at`, `delivered_at`, `delivery_status`, `tracking_number`, `delivery_city`, `delivery_state`, `delivery_postal_code`
- `Carrier`: `carrier_id`, `name`, `service_level`, `support_phone`
- `MarketingCampaign`: `campaign_id`, `campaign_name`, `source`, `medium`, `ad_platform`, `ad_content`, `landing_path`, `click_id_type`
- `WebSession`: `session_id`, `user_pseudo_id`, `session_start`, `session_date`, `device_category`, `geo_city`, `geo_state`, `traffic_source`, `traffic_medium`, `traffic_campaign`, `ad_content`, `gclid`, `fbclid`, `page_referrer`, `landing_page`, `engaged_session`
- `UserInteraction`: `event_id`, `user_pseudo_id`, `event_timestamp`, `event_name`, `event_category`, `event_label`, `page_location`, `page_title`, `page_referrer`, `event_value`

## Notes
- `WebSession` and `UserInteraction` are modeled in a GA4-like raw format so attribution and funnel queries can be explored directly in Neo4j.
- Provider subtypes are represented with secondary labels (`Doctor`, `Consultant`, `Nurse`) in addition to the base `Provider` label.
- `SalesOrder`, `Delivery`, `Carrier`, and `Pharmacy` let you traverse from clinical events through prescription fulfillment and last-mile delivery.

## Constraints and Indexes
See `cypher/migrations/001_constraints.cypher`.
