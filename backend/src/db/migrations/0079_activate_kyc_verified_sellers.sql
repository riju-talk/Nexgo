-- Sellers whose KYC was verified but who still sit in 'onboarding' (verifying KYC never moved them on before):
-- they are Active. Suspended sellers are left alone. The KYC decision now does this itself (routes/kyc.ts).
UPDATE sellers s SET state = 'active', updated_at = now()
  FROM seller_kyc k
 WHERE k.seller_id = s.id AND k.status = 'verified' AND s.state = 'onboarding';
