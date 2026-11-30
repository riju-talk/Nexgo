-- The couriers this platform's Shiprocket account can actually book, so Admin > Assign courier & rates lists them "via shiprocket".
-- Source: Shiprocket's own price checks (GET /courier/serviceability/) read on 2026-11-30 over 16 lanes x 6 weights x COD/prepaid:
-- 34 couriers came back. Couriers on Shiprocket's general list that never come back in a price check cannot be booked
-- (booking refuses a courier the price check does not offer), so they are not added. Admin > Integrations > Fetch couriers runs the same check.
-- Nothing is offered to a seller until an admin assigns the courier and a rate card. Re-running is safe.
INSERT INTO courier_aggregators (code, label) VALUES ('shiprocket', 'Shiprocket') ON CONFLICT (code) DO NOTHING;

INSERT INTO courier_providers (code, name, integration_state, supports_cod, supports_reverse, aggregator)
VALUES
  ('amazon-shiprocket', 'Amazon', 'live', true, false, 'shiprocket'),
  ('delhivery-shiprocket', 'Delhivery', 'live', true, false, 'shiprocket'),
  ('dtdc-shiprocket', 'DTDC', 'live', true, false, 'shiprocket'),
  ('ekart-shiprocket', 'Ekart', 'live', true, false, 'shiprocket'),
  ('rocket-xpress-shiprocket', 'Rocket Xpress', 'live', true, false, 'shiprocket'),
  ('shadowfax-shiprocket', 'Shadowfax', 'live', true, false, 'shiprocket'),
  ('shiprocket-cargo-shiprocket', 'Shiprocket Cargo', 'live', false, false, 'shiprocket'),
  ('xpressbees-shiprocket', 'Xpressbees', 'live', true, false, 'shiprocket')
ON CONFLICT (code) DO UPDATE SET aggregator = EXCLUDED.aggregator, integration_state = 'live';

INSERT INTO courier_services (provider_id, code, display_name, service_type, service_provider, external_service_id)
SELECT p.id, v.code, v.display_name, v.service_type, 'Shiprocket', v.external_service_id
FROM (VALUES
  ('amazon-shiprocket', 'amazon-cod-surface-500gm-195', 'Amazon COD Surface 500gm', 'surface', '195'),
  ('amazon-shiprocket', 'amazon-prepaid-surface-500g-142', 'Amazon Prepaid Surface 500g', 'surface', '142'),
  ('amazon-shiprocket', 'amazon-shipping-surface-10kg-181', 'Amazon Shipping Surface 10kg', 'surface', '181'),
  ('amazon-shiprocket', 'amazon-shipping-surface-1kg-29', 'Amazon Shipping Surface 1kg', 'surface', '29'),
  ('amazon-shiprocket', 'amazon-shipping-surface-2kg-32', 'Amazon Shipping Surface 2kg', 'surface', '32'),
  ('amazon-shiprocket', 'amazon-shipping-surface-5kg-4', 'Amazon Shipping Surface 5kg', 'surface', '4'),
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
  ('xpressbees-shiprocket', 'xpressbees-surface-10kg-159', 'Xpressbees Surface 10kg', 'surface', '159'),
  ('xpressbees-shiprocket', 'xpressbees-surface-20kg-160', 'Xpressbees Surface 20kg', 'surface', '160'),
  ('xpressbees-shiprocket', 'xpressbees-surface-2kg-24', 'Xpressbees Surface 2kg', 'surface', '24'),
  ('xpressbees-shiprocket', 'xpressbees-surface-5kg-25', 'Xpressbees Surface 5kg', 'surface', '25')
) AS v(provider_code, code, display_name, service_type, external_service_id)
JOIN courier_providers p ON p.code = v.provider_code AND p.aggregator = 'shiprocket'
ON CONFLICT (provider_id, code) DO UPDATE SET external_service_id = EXCLUDED.external_service_id, display_name = EXCLUDED.display_name, is_active = true;
