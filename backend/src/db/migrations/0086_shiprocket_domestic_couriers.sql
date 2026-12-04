-- Every DOMESTIC courier on the platform's Shiprocket account, so Admin > Assign courier & rates lists them all "via Shiprocket".
-- Source: GET /courier/courierListWithCounts read live on 2026-12-04: 177 couriers = 55 domestic (service_type 1), 67 international (0),
-- 9 reverse (2), 46 hyperlocal (3). Only the 55 domestic ones are here; international / reverse / hyperlocal rows from 0081 are untouched.
-- Shiprocket's status 0 = active, 1 = switched off on the account. external_service_id = Shiprocket's courier id.
-- The client will choose which to keep: to drop a courier, delete its line below before this migration is deployed.
-- Being listed does not promise every lane: booking still runs Shiprocket's price check and refuses, with the reason, a courier it does not offer.
-- New providers start with supports_cod = false; existing providers keep their settings. Nothing reaches a seller until an admin assigns the
-- courier and a rate card. Re-running is safe.
INSERT INTO courier_aggregators (code, label) VALUES ('shiprocket', 'Shiprocket') ON CONFLICT (code) DO NOTHING;

INSERT INTO courier_providers (code, name, integration_state, supports_cod, supports_reverse, aggregator)
VALUES
  ('amazon-shiprocket', 'Amazon', 'live', false, false, 'shiprocket'),
  ('blue-dart-shiprocket', 'Blue Dart', 'live', false, false, 'shiprocket'),
  ('delhivery-shiprocket', 'Delhivery', 'live', false, false, 'shiprocket'),
  ('dtdc-shiprocket', 'DTDC', 'live', false, false, 'shiprocket'),
  ('ecom-express-shiprocket', 'Ecom Express', 'live', false, false, 'shiprocket'),
  ('ekart-shiprocket', 'Ekart', 'live', false, false, 'shiprocket'),
  ('india-post-shiprocket', 'India Post', 'live', false, false, 'shiprocket'),
  ('rocket-xpress-shiprocket', 'Rocket Xpress', 'live', false, false, 'shiprocket'),
  ('shadowfax-shiprocket', 'Shadowfax', 'live', false, false, 'shiprocket'),
  ('shiprocket-cargo-shiprocket', 'Shiprocket Cargo', 'live', false, false, 'shiprocket'),
  ('ubi-shiprocket', 'UBI', 'live', false, false, 'shiprocket'),
  ('xpressbees-shiprocket', 'Xpressbees', 'live', false, false, 'shiprocket')
ON CONFLICT (code) DO UPDATE SET aggregator = EXCLUDED.aggregator, integration_state = 'live';

INSERT INTO courier_services (provider_id, code, display_name, service_type, service_provider, external_service_id)
SELECT p.id, v.code, v.display_name, v.service_type, 'Shiprocket', v.external_service_id
FROM (VALUES
  -- Active on Shiprocket and seen in its price checks (36)
  ('amazon-shiprocket', 'amazon-cod-surface-500gm-195', 'Amazon COD Surface 500gm', 'surface', '195'),
  ('amazon-shiprocket', 'amazon-prepaid-surface-500g-142', 'Amazon Prepaid Surface 500g', 'surface', '142'),
  ('amazon-shiprocket', 'amazon-shipping-surface-10kg-181', 'Amazon Shipping Surface 10kg', 'surface', '181'),
  ('amazon-shiprocket', 'amazon-shipping-surface-1kg-29', 'Amazon Shipping Surface 1kg', 'surface', '29'),
  ('amazon-shiprocket', 'amazon-shipping-surface-2kg-32', 'Amazon Shipping Surface 2kg', 'surface', '32'),
  ('amazon-shiprocket', 'amazon-shipping-surface-5kg-4', 'Amazon Shipping Surface 5kg', 'surface', '4'),
  ('delhivery-shiprocket', 'delhivery-250gm-608', 'Delhivery 250gm', 'surface', '608'),
  ('delhivery-shiprocket', 'delhivery-air-10', 'Delhivery Air', 'air', '10'),
  ('delhivery-shiprocket', 'delhivery-surface-43', 'Delhivery Surface', 'surface', '43'),
  ('delhivery-shiprocket', 'delhivery-surface-10kg-100', 'Delhivery Surface 10kg', 'surface', '100'),
  ('delhivery-shiprocket', 'delhivery-surface-2-kgs-44', 'Delhivery Surface 2 Kgs', 'surface', '44'),
  ('delhivery-shiprocket', 'delhivery-surface-20kg-101', 'Delhivery Surface 20kg', 'surface', '101'),
  ('delhivery-shiprocket', 'delhivery-surface-5kg-39', 'Delhivery Surface 5kg', 'surface', '39'),
  ('dtdc-shiprocket', 'dtdc-air-500gm-196', 'DTDC Air 500gm', 'air', '196'),
  ('dtdc-shiprocket', 'dtdc-surface-6', 'DTDC Surface', 'surface', '6'),
  ('dtdc-shiprocket', 'dtdc-surface-10kg-207', 'DTDC Surface 10kg', 'surface', '207'),
  ('dtdc-shiprocket', 'dtdc-surface-20kg-208', 'DTDC Surface 20kg', 'surface', '208'),
  ('dtdc-shiprocket', 'dtdc-surface-2kg-82', 'DTDC Surface 2kg', 'surface', '82'),
  ('dtdc-shiprocket', 'dtdc-surface-5kg-18', 'DTDC Surface 5kg', 'surface', '18'),
  ('ekart-shiprocket', 'ekart-10kg-new-676', 'Ekart 10Kg New', 'surface', '676'),
  ('ekart-shiprocket', 'ekart-5kg-new-851', 'Ekart 5Kg New', 'surface', '851'),
  ('ekart-shiprocket', 'ekart-logistics-surface-54', 'Ekart Logistics Surface', 'surface', '54'),
  ('ekart-shiprocket', 'ekart-surface-20kg-499', 'Ekart Surface 20Kg', 'surface', '499'),
  ('ekart-shiprocket', 'ekart-surface-2kg-170', 'Ekart Surface 2kg', 'surface', '170'),
  ('rocket-xpress-shiprocket', 'rocket-xpress-15061', 'Rocket Xpress', 'surface', '15061'),
  ('shadowfax-shiprocket', 'shadowfax-heavy-10kg-766', 'Shadowfax Heavy 10Kg', 'surface', '766'),
  ('shadowfax-shiprocket', 'shadowfax-heavy-5kg-765', 'Shadowfax Heavy 5Kg', 'surface', '765'),
  ('shadowfax-shiprocket', 'shadowfax-surface-58', 'Shadowfax Surface', 'surface', '58'),
  ('shadowfax-shiprocket', 'shadowfax-surface-2kg-614', 'Shadowfax Surface 2Kg', 'surface', '614'),
  ('shiprocket-cargo-shiprocket', 'shiprocket-cargo-901', 'Shiprocket Cargo', 'surface', '901'),
  ('xpressbees-shiprocket', 'xpressbees-air-33', 'Xpressbees Air', 'air', '33'),
  ('xpressbees-shiprocket', 'xpressbees-surface-51', 'Xpressbees Surface', 'surface', '51'),
  ('xpressbees-shiprocket', 'xpressbees-surface-10kg-159', 'Xpressbees Surface 10kg', 'surface', '159'),
  ('xpressbees-shiprocket', 'xpressbees-surface-20kg-160', 'Xpressbees Surface 20kg', 'surface', '160'),
  ('xpressbees-shiprocket', 'xpressbees-surface-2kg-24', 'Xpressbees Surface 2kg', 'surface', '24'),
  ('xpressbees-shiprocket', 'xpressbees-surface-5kg-25', 'Xpressbees Surface 5kg', 'surface', '25'),
  -- Active on Shiprocket, new to NEXGO (8): missing from the 4 Dec price-check sweep (Ekart Logistics Air did appear on other lanes)
  ('ekart-shiprocket', 'ekart-logistics-air-48', 'Ekart Logistics Air', 'air', '48'),
  ('ekart-shiprocket', 'ekart-surface-10kg-130', 'Ekart Surface 10kg', 'surface', '130'),
  ('ekart-shiprocket', 'ekart-surface-5kg-171', 'Ekart Surface 5kg', 'surface', '171'),
  ('india-post-shiprocket', 'india-post-business-parcel-surface-prepaid-225', 'India Post-Business Parcel Surface Prepaid', 'surface', '225'),
  ('india-post-shiprocket', 'india-post-speed-post-air-prepaid-217', 'India Post-Speed Post Air Prepaid', 'air', '217'),
  ('shadowfax-shiprocket', 'shadowfax-air-613', 'Shadowfax Air', 'air', '613'),
  ('shadowfax-shiprocket', 'shadowfax-instant-express-789', 'Shadowfax Instant Express', 'surface', '789'),
  ('ubi-shiprocket', 'ubi-1002', 'UBI', 'surface', '1002'),
  -- Switched OFF on the Shiprocket account (5): booking is refused until Shiprocket switches them on
  ('blue-dart-shiprocket', 'blue-dart-air-1', 'Blue Dart Air', 'air', '1'),
  ('blue-dart-shiprocket', 'blue-dart-surface-55', 'Blue Dart Surface', 'surface', '55'),
  ('blue-dart-shiprocket', 'bluedart-surface-2kg-604', 'BlueDart Surface 2KG', 'surface', '604'),
  ('india-post-shiprocket', 'india-post-speed-post-air-389', 'India Post - Speed Post Air', 'air', '389'),
  ('india-post-shiprocket', 'india-post-business-parcel-surface-396', 'India Post-Business Parcel Surface', 'surface', '396'),
  -- Ecom Express (6): listed active but never offered in a price check
  ('ecom-express-shiprocket', 'ecom-air-500gm-228', 'Ecom Air 500gm', 'air', '228'),
  ('ecom-express-shiprocket', 'ecom-express-surface-14', 'Ecom Express Surface', 'surface', '14'),
  ('ecom-express-shiprocket', 'ecom-express-surface-10kg-320', 'Ecom Express Surface 10kg', 'surface', '320'),
  ('ecom-express-shiprocket', 'ecom-express-surface-2kg-19', 'Ecom Express Surface 2kg', 'surface', '19'),
  ('ecom-express-shiprocket', 'ecom-express-surface-5kg-298', 'Ecom Express Surface 5kg', 'surface', '298'),
  ('ecom-express-shiprocket', 'ecom-premium-and-ros-surface-60', 'Ecom Premium and ROS Surface', 'surface', '60')
) AS v(provider_code, code, display_name, service_type, external_service_id)
JOIN courier_providers p ON p.code = v.provider_code AND p.aggregator = 'shiprocket'
ON CONFLICT (provider_id, code) DO UPDATE SET external_service_id = EXCLUDED.external_service_id, display_name = EXCLUDED.display_name,
  service_type = EXCLUDED.service_type, is_active = true;
