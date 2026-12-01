-- Weight disputes are now imported from the aggregators (Lorrigo GET /billing/disputes) instead of never being created.
-- aggregator + external_ref identify the courier's dispute (one NEXGO row per courier dispute, re-syncs update it).
-- courier_extra_paise = what the aggregator holds from NEXGO's platform wallet (NEXGO's cost); the seller's charge is computed from the
-- seller's own rate card (charge_basis 'rate_card'), or, only when no rate row exists, the courier's amount (charge_basis 'courier_amount').
ALTER TABLE weight_disputes
  ADD COLUMN IF NOT EXISTS aggregator text,
  ADD COLUMN IF NOT EXISTS external_ref text,
  ADD COLUMN IF NOT EXISTS courier_status text,
  ADD COLUMN IF NOT EXISTS courier_extra_paise integer CHECK (courier_extra_paise IS NULL OR courier_extra_paise >= 0),
  ADD COLUMN IF NOT EXISTS charge_basis text CHECK (charge_basis IS NULL OR charge_basis IN ('rate_card', 'courier_amount')),
  ADD COLUMN IF NOT EXISTS admin_alerted_at timestamptz,
  ADD COLUMN IF NOT EXISTS synced_at timestamptz;

CREATE UNIQUE INDEX IF NOT EXISTS weight_disputes_external_uq ON weight_disputes (aggregator, external_ref) WHERE external_ref IS NOT NULL;
