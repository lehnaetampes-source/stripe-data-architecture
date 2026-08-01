-- ============================================================
-- STRIPE BUSINESS CASE — Données de démonstration
-- À coller dans Supabase SQL Editor APRÈS le script 01
-- ============================================================

-- COUNTRIES
INSERT INTO countries (country_code, country_name, region, gdpr_scope, ccpa_scope) VALUES
  ('FR', 'France',          'EMEA',     true,  false),
  ('DE', 'Germany',         'EMEA',     true,  false),
  ('GB', 'United Kingdom',  'EMEA',     true,  false),
  ('US', 'United States',   'Americas', false, true),
  ('JP', 'Japan',           'APAC',     false, false),
  ('SG', 'Singapore',       'APAC',     false, false)
ON CONFLICT DO NOTHING;

-- MERCHANTS
INSERT INTO merchants (merchant_id, business_name, merchant_type, country_code, mcc_code, risk_level, stripe_account) VALUES
  ('a1b2c3d4-0001-0001-0001-000000000001', 'Airbnb Europe',     'marketplace',   'IE', '7011', 'standard', 'acct_airbnb_eu'),
  ('a1b2c3d4-0002-0002-0002-000000000002', 'Spotify AB',        'subscription',  'SE', '7929', 'standard', 'acct_spotify'),
  ('a1b2c3d4-0003-0003-0003-000000000003', 'Shopify Merchant',  'ecommerce',     'US', '5999', 'elevated', 'acct_shopify_01'),
  ('a1b2c3d4-0004-0004-0004-000000000004', 'Bolt Food FR',      'food_delivery', 'FR', '5812', 'standard', 'acct_bolt_fr'),
  ('a1b2c3d4-0005-0005-0005-000000000005', 'Crypto Exchange X', 'crypto',        'MT', '6051', 'high',     'acct_crypto_x')
ON CONFLICT DO NOTHING;

-- CUSTOMERS
INSERT INTO customers (customer_id, email, name, country_code, kyc_status, risk_score) VALUES
  ('b1c2d3e4-0001-0001-0001-000000000001', 'alice.martin@gmail.com',  'Alice Martin',  'FR', 'verified', 0.05),
  ('b1c2d3e4-0002-0002-0002-000000000002', 'bob.smith@outlook.com',   'Bob Smith',     'US', 'verified', 0.12),
  ('b1c2d3e4-0003-0003-0003-000000000003', 'carlos.lopez@yahoo.com',  'Carlos Lopez',  'DE', 'verified', 0.08),
  ('b1c2d3e4-0004-0004-0004-000000000004', 'diana.chen@hotmail.com',  'Diana Chen',    'SG', 'pending',  0.35),
  ('b1c2d3e4-0005-0005-0005-000000000005', 'eve.nguyen@gmail.com',    'Eve Nguyen',    'FR', 'verified', 0.02),
  ('b1c2d3e4-0006-0006-0006-000000000006', 'frank.bauer@gmail.com',   'Frank Bauer',   'DE', 'rejected', 0.91),
  ('b1c2d3e4-0007-0007-0007-000000000007', 'grace.kim@naver.com',     'Grace Kim',     'JP', 'verified', 0.07),
  ('b1c2d3e4-0008-0008-0008-000000000008', 'hector.russo@gmail.com',  'Hector Russo',  'GB', 'verified', 0.15)
ON CONFLICT DO NOTHING;

-- PAYMENT_METHODS
INSERT INTO payment_methods (method_id, customer_id, method_type, provider, last_four, token_vault, is_default) VALUES
  ('c1d2e3f4-0001-0001-0001-000000000001', 'b1c2d3e4-0001-0001-0001-000000000001', 'card',          'visa',       '4242', 'tok_visa_alice',   true),
  ('c1d2e3f4-0002-0002-0002-000000000002', 'b1c2d3e4-0002-0002-0002-000000000002', 'card',          'mastercard', '5555', 'tok_mc_bob',       true),
  ('c1d2e3f4-0003-0003-0003-000000000003', 'b1c2d3e4-0003-0003-0003-000000000003', 'bank_transfer', null,         null,   'tok_sepa_carlos',  true),
  ('c1d2e3f4-0004-0004-0004-000000000004', 'b1c2d3e4-0004-0004-0004-000000000004', 'card',          'visa',       '0000', 'tok_visa_diana',   true),
  ('c1d2e3f4-0005-0005-0005-000000000005', 'b1c2d3e4-0005-0005-0005-000000000005', 'wallet',        'apple_pay',  null,   'tok_applepay_eve', true),
  ('c1d2e3f4-0006-0006-0006-000000000006', 'b1c2d3e4-0006-0006-0006-000000000006', 'card',          'visa',       '1234', 'tok_visa_frank',   true)
ON CONFLICT DO NOTHING;

-- TRANSACTIONS
INSERT INTO transactions (transaction_id, merchant_id, customer_id, method_id, amount, currency, amount_usd, fx_rate, status, device_type, ip_address, country_code, fraud_score, is_flagged, created_at) VALUES
  ('d1e2f3a4-0001-0001-0001-000000000001', 'a1b2c3d4-0001-0001-0001-000000000001', 'b1c2d3e4-0001-0001-0001-000000000001', 'c1d2e3f4-0001-0001-0001-000000000001', 12000, 'EUR', 13080, 1.0900, 'succeeded',  'mobile',  '82.64.52.10',    'FR', 0.0200, false, NOW() - INTERVAL '5 days'),
  ('d1e2f3a4-0002-0002-0002-000000000002', 'a1b2c3d4-0002-0002-0002-000000000002', 'b1c2d3e4-0002-0002-0002-000000000002', 'c1d2e3f4-0002-0002-0002-000000000002',  999, 'USD',   999, 1.0000, 'succeeded',  'desktop', '72.21.196.1',    'US', 0.0100, false, NOW() - INTERVAL '4 days'),
  ('d1e2f3a4-0003-0003-0003-000000000003', 'a1b2c3d4-0003-0003-0003-000000000003', 'b1c2d3e4-0003-0003-0003-000000000003', 'c1d2e3f4-0003-0003-0003-000000000003', 45000, 'EUR', 49050, 1.0900, 'succeeded',  'desktop', '79.114.39.5',    'DE', 0.0500, false, NOW() - INTERVAL '3 days'),
  ('d1e2f3a4-0004-0004-0004-000000000004', 'a1b2c3d4-0005-0005-0005-000000000005', 'b1c2d3e4-0004-0004-0004-000000000004', 'c1d2e3f4-0004-0004-0004-000000000004', 250000,'USD', 250000,1.0000, 'failed',     'mobile',  '185.220.101.50', 'SG', 0.9200, true,  NOW() - INTERVAL '2 days'),
  ('d1e2f3a4-0005-0005-0005-000000000005', 'a1b2c3d4-0004-0004-0004-000000000004', 'b1c2d3e4-0005-0005-0005-000000000005', 'c1d2e3f4-0005-0005-0005-000000000005',  3500, 'EUR',  3815, 1.0900, 'succeeded',  'mobile',  '90.84.228.201',  'FR', 0.0100, false, NOW() - INTERVAL '1 day'),
  ('d1e2f3a4-0006-0006-0006-000000000006', 'a1b2c3d4-0005-0005-0005-000000000005', 'b1c2d3e4-0006-0006-0006-000000000006', 'c1d2e3f4-0006-0006-0006-000000000006', 180000,'USD', 180000,1.0000, 'chargeback', 'desktop', '194.165.16.77',  'MT', 0.9800, true,  NOW() - INTERVAL '6 hours'),
  ('d1e2f3a4-0007-0007-0007-000000000007', 'a1b2c3d4-0001-0001-0001-000000000001', 'b1c2d3e4-0007-0007-0007-000000000007', null,                                    8500, 'JPY',    58, 0.0068, 'succeeded',  'mobile',  '126.50.1.200',   'JP', 0.0300, false, NOW() - INTERVAL '3 hours'),
  ('d1e2f3a4-0008-0008-0008-000000000008', 'a1b2c3d4-0002-0002-0002-000000000002', 'b1c2d3e4-0008-0008-0008-000000000008', 'c1d2e3f4-0002-0002-0002-000000000002',  1499, 'GBP',  1904, 1.2700, 'succeeded',  'desktop', '86.26.193.1',    'GB', 0.0200, false, NOW() - INTERVAL '1 hour')
ON CONFLICT DO NOTHING;

-- REFUNDS
INSERT INTO refunds (transaction_id, amount, reason, status, initiated_by) VALUES
  ('d1e2f3a4-0003-0003-0003-000000000003', 45000, 'customer_request', 'succeeded', 'customer');

-- DISPUTES
INSERT INTO disputes (transaction_id, amount, reason_code, status, evidence_due) VALUES
  ('d1e2f3a4-0006-0006-0006-000000000006', 180000, 'fraudulent', 'warning_needs_response', NOW() + INTERVAL '7 days');

SELECT 'Données insérées avec succès ! ' ||
       (SELECT COUNT(*) FROM transactions) || ' transactions, ' ||
       (SELECT COUNT(*) FROM customers) || ' clients, ' ||
       (SELECT COUNT(*) FROM merchants) || ' marchands.' AS message;
